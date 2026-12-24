class_name Multiworld extends Node

# RANDOM generation: plays worlds that a multiworld shuffled.
#
# Connects runs to an Archipelago server, which then decides what is where. A child of the run
# session, which plays them. The game only calls `attach` when its main scene starts

var client := ArchipelagoClient.new()

var _session: RunSession
var _is_goal_told := false


static func attach(session: RunSession):
	if session.has_node(^"Multiworld"): return
	var multiworld := Multiworld.new()
	multiworld.name = "Multiworld"
	multiworld._session = session
	session.add_child(multiworld)


func _ready() -> void:
	add_child(client)
	var console := _session.console
	client.joined.connect(_on_joined)
	client.items_received.connect(_on_items_received)
	client.locations_checked.connect(_on_locations_checked)
	client.message_received.connect(_session.announce)
	client.details_received.connect(console.write)
	_session.run_started.connect(_on_run_started)
	_session.run_left.connect(client.close)
	_session.location_checked.connect(func(id: int): if _is_ours(): client.check([id] as Array[int]))
	_session.items_changed.connect(_tell_goal)
	console.add_command("connect", "connect <host:port> <slot> [password]", "join a multiworld", 2, 3, _connect)
	console.add_command("disconnect", "disconnect", "leave the server; the run goes on", 0, 0, _disconnect)
	console.add_command("say", "say <text>", "chat, or server commands such as !hint", 1, 99, func(_words: PackedStringArray, text: String): client.say(text))


# Whether the current run belongs to the server we are connected to
func _is_ours() -> bool:
	return client.is_joined() and _session.run != null and _session.run.server != ""


func _connect(words: PackedStringArray, _text: String):
	_session.announce("Connecting to %s ..." % words[0])
	client.open(words[0], words[1], words[2] if words.size() == 3 else "")


func _disconnect(_words: PackedStringArray, _text: String):
	client.close()
	_session.announce("Disconnected")


# Resumed runs join their server again. Others leave it
func _on_run_started(run: WorldRun):
	_is_goal_told = false
	if not run.server: client.close()
	elif not client.is_joined():
		_session.announce("Going on with %s's run. If the server has a password, use connect" % run.slot)
		client.open(run.server, run.slot)


func _on_joined(seed_name: String, slot_data: Dictionary, checked: Array[int]):
	var run := _session.run
	var is_new := not run or run.seed_name != seed_name or run.slot != client.slot()
	if is_new: run = WorldRun.open(seed_name, client.slot())
	run.server = client.address()
	run.plan = slot_data.plan
	run.goal = slot_data.goal
	run.hints = slot_data.get("hints", {})
	if is_new: _session.start(run)
	client.check(run.checked.filter(func(id: int) -> bool: return id not in checked))
	_session.mark_checked(checked)
	_tell_goal()


func _on_items_received(first_index: int, received: Array[int]):
	if not _is_ours(): return
	var known := _session.run.received.size()
	if first_index > known: client.ask_for_items()
	else: _session.receive(received.slice(known - first_index))


func _on_locations_checked(locations: Array[int]):
	if _is_ours(): _session.mark_checked(locations)


func _tell_goal():
	if _is_goal_told or not _is_ours() or not _session.run.is_goal_reached(_session.items): return
	_is_goal_told = true
	client.report_goal()
