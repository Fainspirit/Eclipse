class_name ArchipelagoClient extends Node

# Speaks Archipelago's network protocol over a WebSocket. Knows nothing about the game

signal joined(seed_name: String, slot_data: Dictionary, checked: Array[int])
signal items_received(first_index: int, items: Array[int])
signal locations_checked(locations: Array[int]) # By anyone playing this slot
signal message_received(text: String) # News, such as who joined or found something
signal details_received(text: String) # Only worth reading in a list, such as answers to commands

const GAME = "Eclipse"
const VERSION = {"major": 0, "minor": 6, "build": 6, "class": "Version"}
const ALL_ITEMS = 7 # Also the ones from our own world and the starting ones
const GOAL_REACHED = 30 # Client status
const DETAILS = ["Tutorial", "CommandResult", "AdminCommandResult"] # Kinds of messages
const RETRY_SECONDS = 5.0
const CONNECT_SECONDS = 10.0 # Until trying the next address

var _socket: CompressedWebSocket
var _addresses: PackedStringArray # To try, in order
var _address_index := 0
var _slot := ""
var _password := ""
var _seed_name := ""
var _is_wanted := false # Whether to keep trying
var _is_joined := false
var _was_joined := false # Since open was called
var _seconds_left := 0.0 # Until giving up on this address, or trying again
var _players: Dictionary[int, Dictionary] = {} # name, game, by slot number
var _item_names: Dictionary[String, Dictionary] = {} # By game, then id
var _location_names: Dictionary[String, Dictionary] = {}


func _process(delta: float) -> void:
	if not _is_wanted: return
	_seconds_left -= delta
	if not _socket:
		if _seconds_left <= 0.0: _connect()
		return
	_socket.poll()
	for message in _socket.take_messages(): if _socket: _read_packet(message)
	if not _socket: return
	match _socket.state:
		CompressedWebSocket.State.CLOSED: _on_lost()
		CompressedWebSocket.State.CONNECTING: if _seconds_left <= 0.0: _on_lost()


# Address like localhost:38281. Servers on this computer rarely have encryption, others often do
func open(address: String, slot: String, password := ""):
	close()
	if address.contains("://"): _addresses = [address]
	elif address.begins_with("localhost") or address.begins_with("127.0.0.1"): _addresses = ["ws://" + address]
	else: _addresses = ["wss://" + address, "ws://" + address]
	_slot = slot
	_password = password
	_address_index = 0
	_was_joined = false
	_is_wanted = true
	_connect()


func close():
	_is_wanted = false
	_is_joined = false
	if _socket: _socket.close()
	_socket = null


func is_joined() -> bool:
	return _is_joined


func slot() -> String:
	return _slot


# The one that works, once joined
func address() -> String:
	return _addresses[_address_index]


func check(locations: Array[int]):
	if locations: _send({"cmd": "LocationChecks", "locations": locations})


func say(text: String):
	_send({"cmd": "Say", "text": text})


func report_goal():
	_send({"cmd": "StatusUpdate", "status": GOAL_REACHED})


# The server answers with every item so far
func ask_for_items():
	_send({"cmd": "Sync"})


func _connect():
	_socket = CompressedWebSocket.new()
	_seconds_left = CONNECT_SECONDS
	if _socket.open(_addresses[_address_index]) != OK: _on_lost()


func _on_lost():
	_socket = null
	if _is_joined: message_received.emit("Connection lost. Trying again; checks are kept until then")
	_is_joined = false
	_address_index = (_address_index + 1) % _addresses.size()
	if _address_index != 0 and not _was_joined:
		_seconds_left = 0.0
		return
	_seconds_left = RETRY_SECONDS
	if _was_joined: return
	message_received.emit("Can't reach " + _addresses[0].get_slice("://", 1))
	_is_wanted = false


func _send(packet: Dictionary):
	if _socket: _socket.send(JSON.stringify([packet]))


func _read_packet(text: String):
	var packets: Variant = SaveFile.whole_numbers(JSON.parse_string(text))
	if packets is not Array: return
	for packet: Dictionary in packets: _read_command(packet)


func _read_command(packet: Dictionary):
	match packet.cmd:
		"RoomInfo":
			_seed_name = packet.seed_name
			var unknown: Array = packet.games.filter(func(game: String) -> bool: return not _item_names.has(game))
			if unknown: _send({"cmd": "GetDataPackage", "games": unknown})
			_send({"cmd": "Connect", "password": _password, "game": GAME, "name": _slot, "uuid": str(randi()), "version": VERSION,
				"items_handling": ALL_ITEMS, "tags": [], "slot_data": true})
		"DataPackage":
			for game: String in packet.data.games:
				_item_names[game] = _by_id(packet.data.games[game].item_name_to_id)
				_location_names[game] = _by_id(packet.data.games[game].location_name_to_id)
		"ConnectionRefused":
			message_received.emit("Refused: " + ", ".join(packet.get("errors", [])))
			close()
		"Connected":
			_is_joined = true
			_was_joined = true
			for player in packet.players: _players[player.slot] = {"name": player.alias, "game": packet.slot_info[str(player.slot)].game}
			joined.emit(_seed_name, packet.slot_data, _ids(packet.checked_locations))
		"ReceivedItems":
			items_received.emit(packet.index, _ids(packet.items.map(func(item: Dictionary) -> int: return item.item)))
		"RoomUpdate":
			if packet.has("checked_locations"): locations_checked.emit(_ids(packet.checked_locations))
		"PrintJSON":
			var text := "".join(packet.data.map(_text_of))
			if packet.get("type", "") in DETAILS: details_received.emit(text)
			else: message_received.emit(text)


func _ids(values: Array) -> Array[int]:
	var ids: Array[int] = []
	ids.assign(values)
	return ids


func _by_id(names: Dictionary) -> Dictionary:
	var result := {}
	for key in names: result[names[key]] = key
	return result


func _text_of(part: Dictionary) -> String:
	var text := str(part.get("text", ""))
	var game: String = _players.get(part.get("player", 0), {}).get("game", "")
	match part.get("type", ""):
		"player_id": return _players.get(int(text), {}).get("name", "Server" if text == "0" else text)
		"item_id": return _item_names.get(game, {}).get(int(text), text)
		"location_id": return _location_names.get(game, {}).get(int(text), text)
	return text
