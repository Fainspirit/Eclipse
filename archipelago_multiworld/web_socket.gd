class_name CompressedWebSocket extends RefCounted

# A WebSocket client that understands compressed messages (permessage-deflate, RFC 7692), which
# Godot's own lacks and Archipelago servers ask for. What it sends stays uncompressed, as the
# standard allows. Text messages only

enum State { CONNECTING, OPEN, CLOSED }
enum Opcode { CONTINUATION = 0, TEXT = 1, CLOSE = 8, PING = 9, PONG = 10 }

const KEY_SUFFIX = "258EAFA5-E914-47DA-95CA-C5AB0DC85B11" # From the standard
const LARGEST_MESSAGE = 1 << 26 # Bytes, unpacked. Other games' item names come in one message
const LARGEST_ANSWER = 1 << 14 # Bytes, to the first request
const INFLATER_BUFFER = 1 << 16 # Bytes
const ZLIB_START: PackedByteArray = [0x78, 0x9c] # Godot only unpacks deflate with this before it
const MESSAGE_END: PackedByteArray = [0x00, 0x00, 0xff, 0xff] # Left out by the sender

var state := State.CLOSED
var is_compressed := false # Whether the server agreed to it
var problem := "" # Why it closed
var tls_options := TLSOptions.client()

var _tcp := StreamPeerTCP.new()
var _stream: StreamPeer # Null until encryption is set up
var _is_encrypted := false
var _host := ""
var _authority := "" # Host and port
var _path := ""
var _key := ""
var _has_asked := false
var _received := PackedByteArray()
var _message := PackedByteArray() # Parts so far
var _is_message_packed := false
var _messages: PackedStringArray
var _inflater: StreamPeerGZIP # One for all messages, as they refer to earlier ones


# ws:// or wss://
func open(url: String) -> Error:
	_is_encrypted = url.begins_with("wss://")
	var address := url.get_slice("://", 1)
	_authority = address.get_slice("/", 0)
	_path = "/" + address.substr(_authority.length() + 1)
	var colon := _authority.rfind(":")
	var has_port := colon > _authority.rfind("]") # Colons in brackets belong to the address
	_host = (_authority.substr(0, colon) if has_port else _authority).trim_prefix("[").trim_suffix("]")
	var port := _authority.substr(colon + 1).to_int() if has_port else 443 if _is_encrypted else 80
	if not _host or port <= 0 or port > 65535: return ERR_INVALID_PARAMETER
	state = State.CONNECTING
	return _tcp.connect_to_host(_host, port)


func poll():
	if state == State.CLOSED: return
	_tcp.poll()
	match _tcp.get_status():
		StreamPeerTCP.STATUS_CONNECTING: return
		StreamPeerTCP.STATUS_NONE, StreamPeerTCP.STATUS_ERROR:
			_fail("Connection lost")
			return
	if not _is_stream_ready(): return
	if not _has_asked: _ask()
	_read()
	if state == State.CONNECTING: _read_answer()
	while state == State.OPEN and _read_frame(): pass


# The messages since the last call
func take_messages() -> PackedStringArray:
	var messages := _messages
	_messages = PackedStringArray()
	return messages


func send(text: String):
	if state == State.OPEN: _send_frame(Opcode.TEXT, text.to_utf8_buffer())


func close():
	if state == State.OPEN: _send_frame(Opcode.CLOSE, PackedByteArray([0x03, 0xe8])) # 1000: normal
	_fail("")


func _fail(reason: String):
	if state == State.CLOSED: return
	state = State.CLOSED
	problem = reason
	_tcp.disconnect_from_host()


# --- Setting up ---


func _is_stream_ready() -> bool:
	if not _is_encrypted:
		_stream = _tcp
		return true
	if not _stream:
		var tls := StreamPeerTLS.new()
		if tls.connect_to_stream(_tcp, _host, tls_options) != OK:
			_fail("Can't encrypt the connection")
			return false
		_stream = tls
	var tls_stream := _stream as StreamPeerTLS
	tls_stream.poll()
	match tls_stream.get_status():
		StreamPeerTLS.STATUS_CONNECTED: return true
		StreamPeerTLS.STATUS_HANDSHAKING: return false
	_fail("Encryption failed or ended")
	return false


func _ask():
	_has_asked = true
	_key = Marshalls.raw_to_base64(Crypto.new().generate_random_bytes(16))
	_stream.put_data(("\r\n".join([
		"GET %s HTTP/1.1" % _path,
		"Host: " + _authority,
		"Upgrade: websocket",
		"Connection: Upgrade",
		"Sec-WebSocket-Key: " + _key,
		"Sec-WebSocket-Version: 13",
		"Sec-WebSocket-Extensions: permessage-deflate",
	]) + "\r\n\r\n").to_utf8_buffer())


func _read_answer():
	var end := _received.get_string_from_ascii().find("\r\n\r\n") if _received.size() < LARGEST_ANSWER else _received.slice(0, LARGEST_ANSWER).get_string_from_ascii().find("\r\n\r\n")
	if end < 0:
		if _received.size() >= LARGEST_ANSWER: _fail("Not a WebSocket server")
		return
	var lines := _received.slice(0, end).get_string_from_ascii().split("\r\n")
	_received = _received.slice(end + 4)
	var headers := {}
	for line in lines.slice(1): headers[line.get_slice(":", 0).strip_edges().to_lower()] = line.substr(line.find(":") + 1).strip_edges()
	if lines[0].get_slice(" ", 1) != "101" or headers.get("sec-websocket-accept", "") != Marshalls.raw_to_base64((_key + KEY_SUFFIX).sha1_buffer()):
		_fail("Not a WebSocket server")
		return
	is_compressed = headers.get("sec-websocket-extensions", "").begins_with("permessage-deflate")
	if is_compressed:
		_inflater = StreamPeerGZIP.new()
		_inflater.start_decompression(true, INFLATER_BUFFER)
		_inflater.put_data(ZLIB_START)
	state = State.OPEN


# --- Frames ---


func _read():
	var count := _stream.get_available_bytes()
	if count <= 0: return
	var data: Array = _stream.get_data(count)
	if data[0] == OK: _received.append_array(data[1])
	else: _fail("Connection lost")


# Returns whether there was a whole one
func _read_frame() -> bool:
	if _received.size() < 2: return false
	var opcode := _received[0] & 0x0f
	var is_last := _received[0] & 0x80 != 0
	var is_packed := _received[0] & 0x40 != 0
	var length := _received[1] & 0x7f
	var start := 2
	if length >= 126:
		start += 2 if length == 126 else 8
		if _received.size() < start: return false
		length = 0
		for i in range(2, start): length = length << 8 | _received[i]
	if _received[1] & 0x80 or length < 0 or _message.size() + length > LARGEST_MESSAGE or is_packed and not is_compressed:
		_fail("The server sent something wrong")
		return false
	if _received.size() < start + length: return false
	var content := _received.slice(start, start + length)
	_received = _received.slice(start + length)
	match opcode:
		Opcode.TEXT, Opcode.CONTINUATION:
			if opcode == Opcode.TEXT: _is_message_packed = is_packed
			_message.append_array(content)
			if is_last: _finish_message()
		Opcode.PING: _send_frame(Opcode.PONG, content)
		Opcode.CLOSE:
			_send_frame(Opcode.CLOSE, content.slice(0, 2))
			_fail(content.slice(2).get_string_from_utf8())
	return true


func _finish_message():
	var content := _message
	_message = PackedByteArray()
	if _is_message_packed: content = _unpack(content)
	if state == State.OPEN: _messages.append(content.get_string_from_utf8())


func _unpack(packed: PackedByteArray) -> PackedByteArray:
	packed.append_array(MESSAGE_END)
	var unpacked := PackedByteArray()
	var done := 0
	while true:
		var put: Array = _inflater.put_partial_data(packed.slice(done))
		done += put[1]
		var count := _inflater.get_available_bytes()
		if count > 0: unpacked.append_array(_inflater.get_data(count)[1])
		if put[0] != OK or unpacked.size() > LARGEST_MESSAGE:
			_fail("The server sent something wrong")
			break
		if put[1] == 0 and count == 0: break
	if done < packed.size(): _fail("The server sent something wrong")
	return unpacked


# Clients have to scramble what they send
func _send_frame(opcode: Opcode, content: PackedByteArray):
	var frame := PackedByteArray([0x80 | opcode])
	var length := content.size()
	if length < 126: frame.append(0x80 | length)
	else:
		var length_bytes := 2 if length < 1 << 16 else 8
		frame.append(0x80 | (126 if length_bytes == 2 else 127))
		for i in range(length_bytes - 1, -1, -1): frame.append(length >> 8 * i & 0xff)
	var mask := Crypto.new().generate_random_bytes(4)
	frame.append_array(mask)
	for i in length: content[i] ^= mask[i % 4]
	frame.append_array(content)
	_stream.put_data(frame)
