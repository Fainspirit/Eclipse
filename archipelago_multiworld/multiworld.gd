class_name Multiworld extends Node

# Connects the game to an Archipelago multiworld. The game only calls `attach` when its main
# scene starts; this stays beside that scene, so it survives restarts, and does nothing until
# the console or the command line starts a run

const HELP = """connect <host:port> <slot> [password]: join a multiworld. Quote names with spaces
resume: go on with the last run, without the server if it can't be reached
disconnect: leave the server; the run goes on
status: goal, items and checks
say <text>: chat, or server commands such as !hint
save_world <name>: keep this run's world, for premade_world in a later yaml
The key left of 1 closes this"""
const TEST_HELP = "check <location>: check a location without going there (test builds only)"

var run: MultiworldRun # Null in a normal game
var client := ArchipelagoClient.new()
var console := MultiworldConsole.new()
var items := MultiworldItems.new()

var _player: Player
var _world: World
var _hud: Hud
var _spell_menu: SpellMenu
var _was_paused := false # Before the console opened
var _is_goal_told := false


# The one call from the game. Deferred, because the tree is still being set up
static func attach(player: Player, world: World, hud: Hud, spell_menu: SpellMenu):
	_attach_to.call_deferred(player.get_tree(), player, world, hud, spell_menu)


static func _attach_to(tree: SceneTree, player: Player, world: World, hud: Hud, spell_menu: SpellMenu):
	if not is_instance_valid(player): return
	var multiworld: Multiworld = tree.root.get_node_or_null(^"Multiworld")
	var is_first := multiworld == null
	if is_first:
		multiworld = Multiworld.new()
		multiworld.name = "Multiworld"
		tree.root.add_child(multiworld)
	multiworld._player = player
	multiworld._world = world
	multiworld._hud = hud
	multiworld._spell_menu = spell_menu
	if multiworld.run: multiworld._set_up_game()
	if is_first: multiworld._run_command_line()


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	add_child(client)
	add_child(console)
	client.joined.connect(_on_joined)
	client.items_received.connect(_on_items_received)
	client.locations_checked.connect(_on_locations_checked)
	client.message_received.connect(console.write)
	console.entered.connect(execute)
	console.toggled.connect(_on_console_toggled)
	console.write("Darklight multiworld. Enter help for the commands")


# --- Commands ---


func execute(line: String):
	var words := _words(line)
	if not words: return
	var arguments := words.slice(1)
	match words[0].to_lower():
		"help": console.write(HELP + ("\n" + TEST_HELP if OS.is_debug_build() else ""))
		"connect" when arguments.size() in [2, 3]:
			console.write("Connecting to %s ..." % arguments[0])
			client.open(arguments[0], arguments[1], arguments[2] if arguments.size() == 3 else "")
		"resume": _resume()
		"disconnect":
			client.close()
			console.write("Disconnected")
		"status": _show_status()
		"say" when arguments: client.say(line.strip_edges().substr(4))
		"save_world" when arguments.size() == 1: _save_world(arguments[0])
		"check" when arguments and OS.is_debug_build(): _check_by_name(line.strip_edges().substr(6).strip_edges())
		_: console.write("Not understood. Enter help for the commands")


# --command="connect localhost:38281 Name" after `--` starts right away
func _run_command_line():
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--command="): execute(argument.trim_prefix("--command="))


# Split at spaces, except in quotes
func _words(line: String) -> PackedStringArray:
	var words: PackedStringArray
	for found in RegEx.create_from_string("\"([^\"]*)\"|(\\S+)").search_all(line): words.append(found.get_string(1) + found.get_string(2))
	return words


func _resume():
	var latest := MultiworldRun.latest()
	if not latest:
		console.write("There is no saved run")
		return
	_start(latest)
	console.write("Resumed %s's run. If the server has a password, use connect instead" % run.slot)
	client.open(run.server, run.slot)


func _show_status():
	console.write("Connected" if client.is_joined() else "Not connected")
	if not run: return
	var goal_items := run.received.filter(func(id: int) -> bool: return items.name_of(id) == run.goal.item).size()
	console.write("%s: world %s, %s %d of %d, %d of %d locations checked" % [run.slot, run.plan.name, run.goal.item, goal_items, run.goal.count,
		run.checked.size(), run.plan.locations.size()])


func _save_world(world_name: String):
	var problem := run.save_world(world_name) if run else "There is no run"
	console.write(problem if problem else "Saved. Use premade_world: %s in a yaml on this computer" % world_name)


func _check_by_name(location_name: String):
	for location in run.plan.locations if run else []:
		if location.name.nocasecmp_to(location_name) != 0: continue
		check(location.id)
		return
	console.write("No such location")


# --- The run ---


func check(location: int):
	if location in run.checked: return
	run.checked.append(location)
	_save()
	client.check([location] as Array[int])


# From the start of the game, so nothing is left of what was played before
func _start(new_run: MultiworldRun):
	run = new_run
	_is_goal_told = false
	get_tree().paused = false
	_was_paused = false
	get_tree().reload_current_scene()
	if console.visible: console.toggle()


func _save():
	if not run.save(): console.write("Could not save the run to " + run.path())


# Makes a fresh game match the run
func _set_up_game():
	_player.spellbook.forget_all()
	var missing := 0
	for location: Dictionary in run.plan.locations:
		var thing := _thing_at(location)
		if not thing: missing += int(location.id not in run.checked)
		elif location.id in run.checked: thing.queue_free()
		else:
			thing.clear_reward()
			thing.collected.connect(check.bind(location.id))
	for id in run.received: items.give(id, _player)
	if missing > 0: console.write("%d locations are not in the game yet. Test builds can use check <location>" % missing)


# Null when the game has nothing there. Anything can be a location that has the signal
# `collected` and the function `clear_reward`, as Pickup does
func _thing_at(location: Dictionary) -> Node:
	return _world.get_node_or_null(NodePath(location.node)) if location.has("node") and is_instance_valid(_world) else null


func _on_joined(seed_name: String, slot_data: Dictionary, checked: Array[int]):
	var is_new := not run or run.seed_name != seed_name or run.slot != client.slot()
	var joined := MultiworldRun.open(seed_name, client.slot()) if is_new else run
	joined.server = client.address()
	joined.plan = slot_data.plan
	joined.goal = slot_data.goal
	if is_new: _start(joined)
	client.check(run.checked.filter(func(id: int) -> bool: return id not in checked))
	_on_locations_checked(checked)
	_tell_goal()


func _on_items_received(first_index: int, received: Array[int]):
	if not run: return
	if first_index > run.received.size():
		client.ask_for_items()
		return
	var fresh := received.slice(run.received.size() - first_index)
	run.received.append_array(fresh)
	_save()
	for id in fresh:
		if is_instance_valid(_player) and not _player.is_dead(): items.give(id, _player)
	if fresh: _show("Received " + (items.name_of(fresh[0]) if fresh.size() == 1 else "%d items" % fresh.size()))
	_tell_goal()


func _on_locations_checked(locations: Array[int]):
	if not run: return
	for location: Dictionary in run.plan.locations:
		if location.id not in locations or location.id in run.checked: continue
		run.checked.append(location.id)
		var thing := _thing_at(location)
		if thing: thing.queue_free()
	_save()


func _tell_goal():
	if _is_goal_told or not client.is_joined() or not run.is_goal_reached(items): return
	_is_goal_told = true
	client.report_goal()
	console.write("Goal reached!")
	_show("Goal reached!")


func _show(text: String):
	if is_instance_valid(_hud): _hud.show_message(text)


# The spell menu would react to typing
func _on_console_toggled(is_open: bool):
	if is_open: _was_paused = get_tree().paused
	get_tree().paused = is_open or _was_paused
	if is_instance_valid(_spell_menu): _spell_menu.set_process(not is_open)
