extends TestCase

# Checks the multiworld's data, saving, and how a run changes the game. Needs no server, except
# for test_live, which only runs through live_test.py

const MAIN = "res://main/main.tscn"
const HOME = "res://archipelago_multiworld"
const ERUPT = 9
const SCALE = 3001
const HEART = 2001


func _run():
	MultiworldRun.folder = "user://test_multiworld_%d" % OS.get_process_id()
	await super()


func _finalize() -> void:
	if not DirAccess.dir_exists_absolute(MultiworldRun.folder): return
	for file in _files_in(MultiworldRun.folder): DirAccess.remove_absolute(file)
	for sub_folder in ["runs", "worlds", ""]: DirAccess.remove_absolute(MultiworldRun.folder.path_join(sub_folder))


# --- Data ---


func test_every_spell_is_an_item():
	var spells: Array[String] = []
	var ids := {}
	for item in _json(HOME + "/data/items.json"):
		ids[item.id] = true
		if item.gives.has("spell"): spells.append(item.gives.spell)
	_expect(ids.size(), _json(HOME + "/data/items.json").size(), "different item ids")
	for spell in Spellbook.load_all(): _expect(spell.resource_path.get_file().get_basename() in spells, true, spell.title + " is an item")
	_expect(spells.size(), Spellbook.load_all().size(), "spells that are items")


func test_premade_locations_are_in_the_game():
	await _restart()
	for file in _files_in(HOME + "/worlds"):
		var plan: Dictionary = _json(file)
		_expect(plan.name, file.get_file().get_basename(), "name of the world in " + file)
		var nodes := {}
		for location in plan.locations:
			var thing := current_scene.world.get_node_or_null(NodePath(location.node)) as Node
			nodes[location.node] = true
			_expect(thing != null and thing.has_signal("collected") and thing.has_method("clear_reward"), true, location.name + " can be collected")
		_expect(nodes.size(), plan.locations.size(), "different things in " + file)


# --- Runs ---


func test_a_normal_game_stays_the_same():
	await _restart()
	_expect(_multiworld().run, null, "the run")
	_expect(_player().spellbook.known.size(), Spellbook.load_all().size(), "known spells")


func test_a_run_changes_what_things_give():
	await _restart()
	var health := _player().health.maximum
	await _begin([ERUPT, SCALE, HEART], [2])
	_expect(_player().spellbook.known.map(func(spell: Spell) -> String: return spell.title), ["Erupt"], "known spells")
	_expect(_player().scales, 1, "golden scales")
	_expect(_player().health.maximum, health + 1, "health")
	_expect(_thing("Field/GoldenScale2"), null, "a location checked before")
	await _take("Field/GoldenScale1")
	_expect(_multiworld().run.checked, [2, 1] as Array[int], "checked locations")
	_expect(_player().scales, 1, "golden scales after taking someone's item")
	await _end()


func test_items_arrive_once():
	await _begin([ERUPT], [])
	_multiworld()._on_items_received(0, [ERUPT, SCALE] as Array[int])
	_multiworld()._on_items_received(2, [SCALE] as Array[int])
	_multiworld()._on_items_received(0, [ERUPT, SCALE, SCALE] as Array[int])
	_expect(_player().scales, 2, "golden scales")
	_expect(_multiworld().run.received.size(), 3, "received items")
	await _end()


func test_a_run_survives_a_restart():
	await _begin([ERUPT], [])
	await _take("Field/GoldenScale1")
	await _restart() # As after dying
	_expect(_thing("Field/GoldenScale1"), null, "the location checked before dying")
	_expect(_player().spellbook.known.size(), 1, "known spells after dying")
	_multiworld().run = null
	var saved := MultiworldRun.latest()
	_expect(saved.checked, [1] as Array[int], "saved locations")
	_expect(saved.received, [ERUPT] as Array[int], "saved items")
	_expect(typeof(saved.plan.locations[0].id), TYPE_INT, "type of a saved id")
	await _end()


func test_worlds_can_be_saved():
	await _begin([], [])
	var run := _multiworld().run
	_expect(run.save_world("../bad") != "", true, "a name with a path is refused")
	_expect(run.save_world("placeholder") != "", true, "the name of a pre-made world is refused")
	_expect(run.save_world("nice"), "", "problem when saving")
	_expect(run.save_world("nice") != "", true, "overwriting is refused")
	_expect(FileAccess.get_file_as_string(MultiworldRun.folder + "/worlds/nice.json").contains("\"id\": 1,"), true, "ids are saved as whole numbers")
	_expect(_json(MultiworldRun.folder + "/worlds/nice.json").locations.size(), run.plan.locations.size(), "saved locations")
	await _end()


func test_console_pauses():
	await _restart()
	_multiworld().console.toggle()
	_expect(paused, true, "paused with the console")
	_multiworld().console.toggle()
	_expect(paused, false, "paused without it")
	_expect(_multiworld()._words("connect \"a b\" c"), PackedStringArray(["connect", "a b", "c"]), "words of a command")


# --- With a server ---


# Checks every location over two connections, and reaches the goal
func test_live():
	var address := ""
	for argument in OS.get_cmdline_user_args(): if argument.begins_with("--server="): address = argument.trim_prefix("--server=")
	if not address: return
	for slot in ["Pre", "Gen"]:
		await _restart()
		_multiworld().execute("connect %s %s" % [address, slot])
		await _until(func() -> bool: return _multiworld().run != null and _multiworld().client.is_joined(), slot + " joins")
		if not _multiworld().run: return
		await _wait(30)
		if slot == "Pre":
			_expect(_player().spellbook.known.size() > 0, true, "spells known from the start")
			await _take("Field/GoldenScale1")
		var ids: Array = _multiworld().run.plan.locations.map(func(location: Dictionary) -> int: return location.id)
		_multiworld().client.close()
		for id in ids.slice(0, 5): _multiworld().check(id) # While away
		_multiworld().execute("resume")
		await _until(func() -> bool: return _multiworld().client.is_joined(), slot + " joins again")
		await _wait(30)
		for id in ids: _multiworld().check(id)
		await _until(func() -> bool: return _multiworld()._is_goal_told, slot + " reaches the goal")
		var known := _multiworld().run.received.filter(func(id: int) -> bool: return id <= 30)
		if slot == "Gen": _expect(known.size(), Spellbook.load_all().size(), "Gen's spells once both worlds are empty")
		_expect(_player().spellbook.known.size(), known.size(), slot + " knows them")
		await _save_shot("multiworld_" + slot)
		_multiworld().console.toggle()
		_multiworld().execute("status")
		await _wait(5)
		await _save_shot("multiworld_console_" + slot)
		_multiworld().console.toggle()
		await _end()


# --- Helpers ---


func _restart():
	change_scene_to_file(MAIN)
	await process_frame
	await process_frame # In real time, several physics ticks can fit in one frame
	await _wait(5)


# As if a run with the placeholder world was going on
func _begin(received: Array[int], checked: Array[int]):
	await _restart()
	var run := MultiworldRun.new()
	run.seed_name = "test"
	run.slot = "Tester"
	run.plan = MultiworldRun.whole_numbers(_json(HOME + "/worlds/placeholder.json"))
	run.goal = {"item": "Gemstone", "count": 3}
	run.received = received
	run.checked = checked
	run.save()
	_multiworld()._start(run)
	await _wait(5)


func _end():
	_multiworld().client.close()
	_multiworld().run = null
	await _restart()


func _take(path: String):
	var thing := _thing(path) as Body
	_player().teleport(thing.global_position, thing.elevation)
	await _wait(10)
	_expect(_thing(path), null, path + " after touching it")


func _until(is_done: Callable, what: String):
	for i in 600:
		if is_done.call(): return
		await create_timer(0.02, true, false, true).timeout
	_expect(false, true, what)


func _thing(path: String) -> Node:
	return current_scene.world.get_node_or_null(NodePath(path))


func _player() -> Player:
	return current_scene.player


func _multiworld() -> Multiworld:
	return root.get_node("Multiworld")


func _json(file: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(file))
