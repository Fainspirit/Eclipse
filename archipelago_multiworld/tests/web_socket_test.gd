extends TestCase

# Checks CompressedWebSocket against a small server in here: encryption, messages in parts, pings and errors

const PORT = 38411
# "Hello" twice, the example of RFC 7692. The second only refers to the first
const FIRST: PackedByteArray = [0xf2, 0x48, 0xcd, 0xc9, 0xc9, 0x07, 0x00]
const SECOND: PackedByteArray = [0xf2, 0x00, 0x11, 0x00, 0x00]

var _server := TCPServer.new()
var _peer: StreamPeer
var _socket: CompressedWebSocket


func test_compressed_messages():
	await _open(false)
	_expect(_socket.is_compressed, true, "compressed")
	_reply([0xc1, FIRST.size()], FIRST)
	_reply([0xc1, SECOND.size()], SECOND)
	_reply([0x81, 2], "ok".to_utf8_buffer())
	_expect(await _messages(3), PackedStringArray(["Hello", "Hello", "ok"]), "messages")
	_close()


func test_parts_and_pings():
	await _open(false)
	_reply([0x41, 3], FIRST.slice(0, 3))
	_reply([0x89, 1], "p".to_utf8_buffer())
	_reply([0x80, 4], FIRST.slice(3))
	_expect(await _messages(1), PackedStringArray(["Hello"]), "a message in two parts")
	await _pump(5)
	var answer: PackedByteArray = _peer.get_data(_peer.get_available_bytes())[1]
	_expect(answer[0], 0x8a, "answer to a ping")
	_expect(answer[6] ^ answer[2], "p".unicode_at(0), "its content")
	_close()


func test_long_messages():
	await _open(false)
	var text := "Eclipse ".repeat(40000)
	_reply([0x81, 127, 0, 0, 0, 0, 0, text.length() >> 16, text.length() >> 8 & 0xff, text.length() & 0xff], text.to_utf8_buffer())
	var received := await _messages(1)
	_expect(received.size() == 1 and received[0] == text, true, "a long message arrives")
	var sent := "x".repeat(70000)
	_socket.send(sent)
	await _pump(5)
	var frame := PackedByteArray()
	for i in 30:
		if _peer.get_available_bytes() > 0: frame.append_array(_peer.get_data(_peer.get_available_bytes())[1])
		await _pump(1)
	_expect(frame.size(), 14 + sent.length(), "bytes of a long message sent")
	_close()


func test_encrypted():
	await _open(true)
	_expect(_socket.state, CompressedWebSocket.State.OPEN, "state with encryption")
	_reply([0xc1, FIRST.size()], FIRST)
	_expect(await _messages(1), PackedStringArray(["Hello"]), "message")
	_close()


func test_closing_and_nonsense():
	await _open(false)
	_reply([0x88, 6], PackedByteArray([0x03, 0xe8]) + "bye!".to_utf8_buffer())
	await _pump(5)
	_expect(_socket.state, CompressedWebSocket.State.CLOSED, "state after the server closes")
	_expect(_socket.problem, "bye!", "reason")
	_close()
	await _open(false)
	_reply([0xc1, 4], PackedByteArray([0xff, 0xff, 0xff, 0xff]))
	await _pump(5)
	_expect(_socket.state, CompressedWebSocket.State.CLOSED, "state after broken data")
	_close()


# --- Helpers ---


func _open(is_encrypted: bool):
	_server.listen(PORT, "127.0.0.1")
	_socket = CompressedWebSocket.new()
	_socket.tls_options = TLSOptions.client_unsafe() # The certificate below is home-made
	_socket.open(("wss" if is_encrypted else "ws") + "://127.0.0.1:%d" % PORT)
	while not _server.is_connection_available(): await _pump(1)
	var tcp := _server.take_connection()
	_peer = tcp
	if is_encrypted:
		var key := Crypto.new().generate_rsa(2048)
		var tls := StreamPeerTLS.new()
		tls.accept_stream(tcp, TLSOptions.server(key, Crypto.new().generate_self_signed_certificate(key)))
		_peer = tls
		for i in 200:
			await _pump(1)
			if tls.get_status() == StreamPeerTLS.STATUS_CONNECTED: break
	var request := ""
	for i in 200:
		await _pump(1)
		if _peer.get_available_bytes() > 0: request += _peer.get_data(_peer.get_available_bytes())[1].get_string_from_ascii()
		if request.contains("\r\n\r\n"): break
	var key_line := request.get_slice("Sec-WebSocket-Key: ", 1).get_slice("\r\n", 0)
	_peer.put_data(("HTTP/1.1 101 Switching Protocols\r\nUpgrade: websocket\r\nConnection: Upgrade\r\nSec-WebSocket-Accept: %s\r\nSec-WebSocket-Extensions: permessage-deflate\r\n\r\n"
		% Marshalls.raw_to_base64((key_line + CompressedWebSocket.KEY_SUFFIX).sha1_buffer())).to_ascii_buffer())
	for i in 100:
		if _socket.state == CompressedWebSocket.State.OPEN: return
		await _pump(1)


func _reply(head: Array, content: PackedByteArray):
	_peer.put_data(PackedByteArray(head) + content)


func _messages(count: int) -> PackedStringArray:
	var messages: PackedStringArray
	for i in 200:
		await _pump(1)
		messages.append_array(_socket.take_messages())
		if messages.size() >= count: break
	return messages


func _pump(times: int):
	for i in times:
		await create_timer(0.005, true, false, true).timeout
		if _peer is StreamPeerTLS and _peer.get_status() in [StreamPeerTLS.STATUS_HANDSHAKING, StreamPeerTLS.STATUS_CONNECTED]: _peer.poll()
		_socket.poll()


func _close():
	_socket.close()
	_peer = null
	_server.stop()
