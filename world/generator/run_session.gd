class_name RunSession extends Node

# BOTH: used for random worlds and for drawn ones.
#
# Plays a world plan in the game: locations give the run's items, which it saves. Works alone, or
# with a multiworld that brings the items. Stays beside the main scene, so it survives restarts,
# and does nothing until a run starts

signal leaving_game # Before another game takes its place
signal run_left
signal run_started(run: WorldRun)
signal location_checked(id: int) # By the player
signal items_changed

const LISTS = ["biomes", "spells"] # Options that aren't numbers, besides the goal

var run: WorldRun # Null in a normal game
var console := Console.new()
var news := NewsFeed.new()
var items := RunItems.new()
var generator := WorldGenerator.new()

var _player: Player
var _world: World
var _hud: Hud
var _spell_menu: SpellMenu
var _builder: WorldBuilder # Of the run's world. Null for one made by hand
var _built_plan := {} # What it was made from
var _coming: Array[int] = [] # Items of locations she just checked
var _was_paused := false # Before the console opened


# For when the main scene starts. The rest is deferred, because the tree is still being set up
static func attach(player: Player, world: World, hud: Hud, spell_menu: SpellMenu) -> RunSession:
	var root := player.get_tree().root
	var session: RunSession = root.get_node_or_null(^"RunSession")
	var is_first := session == null
	if is_first:
		session = RunSession.new()
		session.name = "RunSession"
		root.add_child.call_deferred(session)
	session._player = player
	session._world = world
	session._hud = hud
	session._spell_menu = spell_menu
	session._build_world()
	session._set_up_game.call_deferred()
	if is_first: session._run_command_line.call_deferred()
	return session


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	add_child(console)
	add_child(news)
	console.toggled.connect(_on_console_toggled)
	console.write("Enter help for the commands")
	console.add_command("new_world", "new_world [seed] [option=value ...]", "play a generated world alone", 0, 99, _new_world)
	console.add_command("options", "options", "what new_world and play_world can be given", 0, 0, _show_options)
	console.add_command("play_world", "play_world <name> [seed] [option=value ...]", "play a pre-made or saved world alone", 1, 99, _play_world)
	console.add_command("resume", "resume", "go on with the last run", 0, 0, _resume)
	console.add_command("leave_run", "leave_run", "go back to the title screen. resume returns to the run", 0, 0, _leave_run)
	console.add_command("status", "status", "goal, items and checks", 0, 0, _show_status)
	console.add_command("save_world", "save_world <name>", "keep this run's world for play_world, or premade_world in a yaml", 1, 1, _save_world)
	if OS.is_debug_build():
		console.add_command("check", "check <location>", "check a location without going there (test builds only)", 1, 99, _check_by_name)


# --- The run ---


# From the start of the game, so nothing is left of what was played before
func start(new_run: WorldRun):
	leaving_game.emit()
	run = new_run
	save()
	restart()
	run_started.emit(run)


func leave():
	leaving_game.emit()
	run = null
	restart()
	run_left.emit()


# In the console, and for a moment on the screen
func announce(text: String):
	console.write(text)
	news.add(text)


# How far it is. Empty in a normal game
func goal_text() -> String:
	if not run: return ""
	return "%s: %d of %d" % [run.goal.item, run.goal_items(items), run.goal.count]


func restart():
	_was_paused = false
	if console.visible: console.toggle()
	get_tree().paused = false
	get_tree().reload_current_scene()


# Plays a world without a server. Returns what went wrong, or nothing
func start_alone(plan: Dictionary, seed_number: int, options := {}) -> String:
	generator.complete(plan)
	var contents := generator.make_pool(plan, seed_number, options)
	if contents.has("problem"): return contents.problem
	var placed := ItemPlacer.new(generator).place(plan, contents, seed_number)
	if not placed: return "Found no way to place the items. Try another seed"
	var alone := WorldRun.new()
	alone.slot = "alone"
	alone.seed_name = "%d_%d" % [seed_number, int(Time.get_unix_time_from_system())]
	alone.plan = plan
	alone.goal = contents.goal
	for location in plan.locations: alone.placed.append(items.id_of(placed[location.id]))
	for item in contents.start: alone.received.append(items.id_of(item))
	start(alone)
	return ""


func check(location: int):
	if location in run.checked: return
	run.checked.append(location)
	var place: Dictionary = run.hints.get("places", {}).get(str(location), {})
	if place and not place.player: _coming.append(items.id_of(place.item))
	var item := run.item_at(location)
	if item: _coming.append(item)
	if item: receive([item] as Array[int])
	else: save()
	location_checked.emit(location)


func receive(new_items: Array[int]):
	if not new_items: return
	var had_reached_goal := run.is_goal_reached(items)
	run.received.append_array(new_items)
	_celebrate(new_items)
	save()
	_give_missing()
	_show("Received " + (items.name_of(new_items[0]) if new_items.size() == 1 else "%d items" % new_items.size()))
	if run.is_goal_reached(items) and not had_reached_goal:
		console.write("Goal reached!")
		_show("Goal reached!")
	items_changed.emit()


# Only what she just found herself stops the game
func _celebrate(new_items: Array[int]):
	var best := 0
	var is_here := false
	for id in new_items:
		var was_found := id in _coming
		_coming.erase(id)
		if not items.is_grand(id) or best and (is_here or not was_found): continue
		best = id
		is_here = was_found
	if best and is_instance_valid(_player) and not _player.is_dead(): _player.gained.emit(items.picture_of(best), items.name_of(best), is_here)
	else: Sound.play(&"reward")


# Someone else checked these
func mark_checked(locations: Array[int]):
	for location: Dictionary in run.plan.locations:
		if location.id not in locations or location.id in run.checked: continue
		run.checked.append(location.id)
		if not is_instance_valid(_world) or _world.is_waiting(_path_of(location)): continue # Marked once its room is made
		var thing := _thing_at(location)
		if thing: thing.mark_collected()
	save()


func save():
	if not run.save(): console.write("Could not save the run to " + run.path())


# Before the saved game is loaded. The rooms are the same after dying, so they are only planned once
func _build_world():
	if not run or not WorldBuilder.can_build(run.plan):
		_builder = null
		return
	if not _builder or not is_same(_built_plan, run.plan):
		_builder = WorldBuilder.for_plan(run.plan)
		_built_plan = run.plan
		if not _builder.build(run.plan): _builder = null
	if not _builder:
		console.write("Could not build the rooms of this world")
		return
	if run.game and run.layout != _builder.version(): run.game.erase("world")
	run.layout = _builder.version()
	_world.use_rooms(_builder.rooms, _builder.start)


# Makes a fresh game match the run
func _set_up_game():
	if not run or not is_instance_valid(_player): return
	run.given = run.game.get("given", 0)
	if not run.game: _player.spellbook.forget_all()
	var missing := 0
	for location: Dictionary in run.plan.locations:
		if _world.is_waiting(_path_of(location)): continue
		var thing := _thing_at(location)
		if thing: _set_up(location, thing)
		else: missing += int(location.id not in run.checked)
	_world.room_made.connect(_on_room_made)
	_player.journal.rumors = RunHints.new(run, items).rumors()
	_give_missing()
	if missing > 0: console.write("%d locations are not in the game yet. Test builds can use check <location>" % missing)


func _set_up(location: Dictionary, thing: Node):
	if location.id in run.checked:
		thing.mark_collected()
		return
	thing.clear_reward()
	if run.is_cheap: _make_cheap(thing)
	if thing is ShopWare: _show_ware(thing, int(location.id))
	thing.collected.connect(check.bind(location.id))


# For runs that have few golden scales to find
func _make_cheap(thing: Node):
	if thing is ShopWare: thing.price = ceili(thing.price / 10.0)
	elif thing is QuestGiver and thing.wants_scales(): thing.count = ceili(thing.count / 10.0)


func _on_room_made(room: Room):
	if not run: return
	for location: Dictionary in run.plan.locations:
		var path := _path_of(location)
		if path and path.get_name(0) == room.name: _set_up(location, _world.get_node(path))


# In a multiworld, the server said what lies where. Things for others are wrapped
func _show_ware(ware: ShopWare, location: int):
	var hint: Dictionary = run.hints.get("places", {}).get(str(location), {})
	var item := run.item_at(location)
	if hint and not hint.player: item = items.id_of(hint.item)
	var title := items.name_of(item) if item else ""
	if hint and hint.player: title = "%s, for %s" % [hint.item, hint.player]
	ware.show_as(title, items.picture_of(item))


# Whatever arrived since the game was saved, or while she was dead
func _give_missing():
	if not is_instance_valid(_player) or _player.is_dead(): return
	for id in run.received.slice(run.given): items.give(id, _player)
	run.given = run.received.size()


# Null when the game has nothing there. Anything can be a location that has the signal
# `collected` and the functions `clear_reward` and `mark_collected`, as RewardHolder and Pickup do
func _thing_at(location: Dictionary) -> Node:
	if not is_instance_valid(_world): return null
	return _world.find(_path_of(location))


# Below the world. Empty when the game has nothing there
func _path_of(location: Dictionary) -> NodePath:
	var path := NodePath(location.get("node", ""))
	return _builder.places.get(int(location.id), path) if _builder else path


func _show(text: String):
	if is_instance_valid(_hud): _hud.show_message(text)


# The spell menu would react to typing
func _on_console_toggled(is_open: bool):
	if is_open: _was_paused = get_tree().paused
	get_tree().paused = is_open or _was_paused
	if is_instance_valid(_spell_menu): _spell_menu.set_process(not is_open)


# --- Commands ---


# --command="new_world 42" after `--` starts right away
func _run_command_line():
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--command="): console.execute(argument.trim_prefix("--command="))


func _new_world(words: PackedStringArray, _text: String):
	var options := {}
	var seed_number := _read_options(words, options)
	if seed_number < 0: return
	_report(start_alone(generator.generate(seed_number, options), seed_number, options))


func _play_world(words: PackedStringArray, _text: String):
	var options := {}
	var seed_number := _read_options(words.slice(1), options)
	if seed_number < 0: return
	var plan := WorldRun.read_world(words[0])
	_report(start_alone(plan, seed_number, options) if plan else "There is no world called " + words[0])


func _report(problem: String):
	console.write(problem if problem else "Playing %s with seed %s" % [run.plan.name, run.seed_name.get_slice("_", 0)])


# Fills in the options and returns the seed, a random one without any. -1 when something is wrong
func _read_options(words: PackedStringArray, options: Dictionary) -> int:
	var seed_number := randi() >> 1
	for word in words:
		var key := word.get_slice("=", 0)
		var value := word.substr(key.length() + 1)
		var problem := ""
		if not word.contains("="):
			if word.is_valid_int() and word.to_int() >= 0: seed_number = word.to_int()
			else: problem = "%s is neither a seed nor an option" % word
		else: problem = _read_option(key, value, options)
		if problem:
			console.write(problem + ". Enter options for all of them")
			return -1
	return seed_number


func _read_option(key: String, value: String, options: Dictionary) -> String:
	var names := _choices()
	if names.has(key):
		var chosen := Array(value.split(",", false))
		for choice in chosen: if choice not in names[key]: return "%s can't be %s" % [key, choice]
		if not chosen or key not in LISTS and chosen.size() > 1: return "%s needs a value" % key
		options[key] = chosen if key in LISTS else chosen[0]
		return ""
	for option in generator.number_options() + generator.goal_options():
		if option.name != key: continue
		if not value.is_valid_int() or value.to_int() < option.range[0] or value.to_int() > option.range[1]: return "%s goes from %d to %d" % [key, option.range[0], option.range[1]]
		options[key] = value.to_int()
		return ""
	return "There is no option " + key


func _choices() -> Dictionary:
	var names := func(part: Dictionary) -> String: return part.name
	var spells := generator.items.filter(func(item: Dictionary) -> bool: return item.gives.has("spell")).map(func(item: Dictionary) -> String: return item.gives.spell)
	return {"goal": generator.goals.map(names), "items": ["shuffled", "home"], "biomes": generator.biomes.map(names), "spells": spells}


func _show_options(_words: PackedStringArray, _text: String):
	var choices := _choices()
	for key in choices: console.write("%s=%s: %s" % [key, "a,b" if key in LISTS else "a", ", ".join(choices[key])])
	for option in generator.goal_options() + generator.number_options():
		console.write("%s=%d: %s %d to %d" % [option.name, option.default, option.description, option.range[0], option.range[1]])


func _resume(_words: PackedStringArray, _text: String):
	leaving_game.emit() # So the file is up to date
	var latest := WorldRun.latest()
	if not latest: console.write("There is no saved run")
	else: start(latest)


func _leave_run(_words: PackedStringArray, _text: String):
	if not run:
		console.write("There is no run")
		return
	leave()


func _show_status(_words: PackedStringArray, _text: String):
	if not run:
		console.write("There is no run")
		return
	console.write("%s: world %s, %s, %d of %d locations checked" % [run.slot, run.plan.name, goal_text(), run.checked.size(), run.plan.locations.size()])


func _save_world(words: PackedStringArray, _text: String):
	var problem := run.save_world(words[0]) if run else "There is no run"
	console.write(problem if problem else "Saved as " + words[0])


func _check_by_name(_words: PackedStringArray, location_name: String):
	for location in run.plan.locations if run else []:
		if location.name.nocasecmp_to(location_name) != 0: continue
		check(location.id)
		return
	console.write("No such location")
