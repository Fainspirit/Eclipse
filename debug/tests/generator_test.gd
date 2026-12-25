extends TestCase

# RANDOM generation: a test of it.
#
# Checks world generation without Archipelago, and how a run changes the game

const MAIN = "res://main/main.tscn"
const HOME = "res://world/generator"
const ERUPT = 9
const SCALE = 3001
const HEART = 2001


func _run():
	WorldRun.folder = "user://test_runs_%d" % OS.get_process_id()
	await super()


func _finalize() -> void:
	if not DirAccess.dir_exists_absolute(WorldRun.folder): return
	for file in _files_in(WorldRun.folder): DirAccess.remove_absolute(file)
	for sub_folder in ["runs", "worlds", ""]: DirAccess.remove_absolute(WorldRun.folder.path_join(sub_folder))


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
		if plan.has("map"): continue # The builder's tests check those
		var nodes := {}
		for location in plan.locations:
			var thing := current_scene.world.find(NodePath(location.node)) as Node
			nodes[location.node] = true
			_expect(thing != null and thing.has_signal("collected") and thing.has_method("clear_reward") and thing.has_method("mark_collected"), true, location.name + " can be collected")
		_expect(nodes.size(), plan.locations.size(), "different things in " + file)


# --- Runs ---


func test_a_normal_game_stays_the_same():
	await _restart()
	_expect(_session().run, null, "the run")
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
	_expect(_session().run.checked, [2, 1] as Array[int], "checked locations")
	_expect(_player().scales, 1, "golden scales after taking someone's item")
	await _end()


func test_a_run_decides_what_chests_hold():
	await _begin([], [19])
	_expect(_thing("Field/Chest2").is_taken, true, "a chest checked before is open")
	var chest := _thing("Field/Chest1") as RewardHolder
	_player().teleport(chest.global_position + Vector2(0, 26), 0.0)
	_player().facing = Vector2.UP
	await _wait(5)
	await _hold([&"grab"], 2)
	_expect(chest.is_taken, true, "opened")
	_expect(_session().run.checked, [19, 18] as Array[int], "checked locations")
	_expect(_player().scales, 0, "golden scales from someone's chest")
	await _end()


func test_a_run_survives_a_restart():
	await _begin([ERUPT], [])
	await _take("Field/GoldenScale1")
	await _restart() # As after dying
	_expect(_thing("Field/GoldenScale1"), null, "the location checked before dying")
	_expect(_player().spellbook.known.size(), 1, "known spells after dying")
	_session().run = null
	var saved := WorldRun.latest()
	_expect(saved.checked, [1] as Array[int], "saved locations")
	_expect(saved.received, [ERUPT] as Array[int], "saved items")
	_expect(typeof(saved.plan.locations[0].id), TYPE_INT, "type of a saved id")
	await _end()


func test_worlds_can_be_saved():
	await _begin([], [])
	var run := _session().run
	_expect(run.save_world("../bad") != "", true, "a name with a path is refused")
	_expect(run.save_world("placeholder") != "", true, "the name of a pre-made world is refused")
	_expect(run.save_world("nice"), "", "problem when saving")
	_expect(run.save_world("nice") != "", true, "overwriting is refused")
	_expect(FileAccess.get_file_as_string(WorldRun.folder + "/worlds/nice.json").contains("\"id\": 1,"), true, "ids are saved as whole numbers")
	_expect(_json(WorldRun.folder + "/worlds/nice.json").locations.size(), run.plan.locations.size(), "saved locations")
	await _end()


func test_console_pauses():
	await _restart()
	_session().console.toggle()
	_expect(paused, true, "paused with the console")
	_session().console.toggle()
	_expect(paused, false, "paused without it")
	_expect(_session().console.split("connect \"a b\" c"), PackedStringArray(["connect", "a b", "c"]), "words of a command")


# --- Alone ---


func test_generated_worlds_can_be_finished():
	var generator := WorldGenerator.new()
	var placer := ItemPlacer.new(generator)
	for seed_number in 60:
		var options := {"goal": ["gemstones", "trinkets"][seed_number % 2], "dungeon_count": 1 + seed_number % 8, "puzzle_spells": 1 + seed_number % 12}
		var plan := generator.generate(seed_number, options)
		var contents := generator.make_pool(plan, seed_number, options)
		var placed := placer.place(plan, contents, seed_number)
		_expect(placed.size(), plan.locations.size(), "locations with an item, seed %d" % seed_number)
		_expect(placed.values().count(contents.goal.item) >= contents.goal.count, true, "enough goal items, seed %d" % seed_number)
		if placed: _expect(placer.can_finish(plan, contents, placed), true, "can be finished, seed %d" % seed_number)
		for location in plan.locations: if location.kind == "shop": _expect(placed.get(location.id) in generator.filler_names(), false, "scales for sale, seed %d" % seed_number)


func test_the_old_kingdom_can_be_finished():
	var generator := WorldGenerator.new()
	var plan := generator.complete(WorldRun.read_world("old_kingdom"))
	var placer := ItemPlacer.new(generator)
	for way: String in ["home", "shuffled"]:
		for seed_number in 30:
			var contents := generator.make_pool(plan, seed_number, {"items": way})
			var placed := placer.place(plan, contents, seed_number)
			_expect(not placed.is_empty() and placer.can_finish(plan, contents, placed), true, "can be finished, %s, seed %d" % [way, seed_number])
			for item in contents.start: _expect(item in placed.values(), false, "%s is there twice, %s, seed %d" % [item, way, seed_number])


# In a story game, a ware she can't do without costs at most half of the golden scales that lie in reach before it
func test_needed_wares_can_be_paid():
	var generator := WorldGenerator.new()
	var plan := generator.complete(WorldRun.read_world("old_kingdom"))
	var placer := ItemPlacer.new(generator)
	var prices := {}
	for room: Dictionary in MapBuilder.read_map(plan.map).rooms: for id: String in room.get("location_details", {}): if room.location_details[id].has("price"): prices[int(id)] = int(room.location_details[id].price)
	var scales := {}
	for item in generator.items: scales[item.name] = int(item.gives.get("scales", 0))
	for ware: Dictionary in plan.locations.filter(func(location: Dictionary) -> bool: return location.kind == "shop" and location.has("home")):
		if placer._spells_by_item[ware.home] not in generator.needed_spells(plan): continue
		_expect(prices.has(int(ware.id)), true, "a price for " + ware.name)
		for seed_number in 30:
			var contents := generator.make_pool(plan, seed_number, {"items": "home"})
			var placed := placer.place(plan, contents, seed_number)
			var without := placed.duplicate()
			without.erase(ware.id)
			var there := 0
			for id in placer._reachable(plan, without, contents.start): there += scales.get(without.get(id, ""), 0)
			_expect(there >= 2 * prices[int(ware.id)], true, "%d golden scales before %s, seed %d" % [there, ware.name, seed_number])


func test_shops_never_sell_golden_scales():
	var generator := WorldGenerator.new()
	for seed_number in 20:
		var options := {"shop_items": 20, "spells": ["flame", "hook"], "goal": "gemstones"}
		var plan := generator.generate(seed_number, options)
		var placed := ItemPlacer.new(generator).place(plan, generator.make_pool(plan, seed_number, options), seed_number)
		_expect(placed.size(), plan.locations.size(), "locations with an item, seed %d" % seed_number)
		for location in plan.locations: if location.kind == "shop": _expect(placed.get(location.id) in generator.filler_names(), false, "scales for sale, seed %d" % seed_number)


func test_items_can_lie_at_home_and_hints_follow_them():
	var generator := WorldGenerator.new()
	var items := RunItems.new()
	for way: String in ["home", "shuffled"]:
		var plan := generator.complete(WorldRun.read_world("old_kingdom"))
		var contents := generator.make_pool(plan, 3, {"items": way})
		var run := WorldRun.new()
		run.plan = plan
		var placed := ItemPlacer.new(generator).place(plan, contents, 3)
		for location in plan.locations: run.placed.append(items.id_of(placed[location.id]))
		var rumors := RunHints.new(run, items).rumors()
		for location in plan.locations:
			if way == "home" and location.has("home"):
				_expect(placed[location.id], location.home, "what lies at " + location.name)
				_expect(rumors.has(str(int(location.id))), false, "another hint for " + location.name)
			elif placed[location.id] == "Flame": _expect(rumors.flame[-1].contains(location.name), true, "the hint names " + location.name)
	var journal := Journal.new()
	journal.rumors = {"flame": PackedStringArray(["It is gone."])}
	_expect(" ".join(journal.hear("flame", ["Under the stump."])), "It is gone.", "what is said instead")
	_expect(journal.hint, "It is gone.", "what is kept")
	_expect(" ".join(journal.hear("hook", ["In the keep."])), "In the keep.", "what is said as usual")


func test_unfinishable_worlds_are_noticed():
	var generator := WorldGenerator.new()
	var plan := generator.complete(WorldRun.read_world("placeholder"))
	var contents := generator.make_pool(plan, 1)
	var placed := ItemPlacer.new(generator).place(plan, contents, 1)
	var buried: int = plan.locations.filter(func(location: Dictionary) -> bool: return location.obstacles and location.kind != "reward")[0].id
	var erupt: int = placed.find_key("Erupt")
	placed[erupt] = placed[buried]
	placed[buried] = "Erupt"
	_expect(ItemPlacer.new(generator).can_finish(plan, contents, placed), false, "can be finished with Erupt under the earth")


func test_new_data_needs_no_code():
	var generator := WorldGenerator.new()
	generator.biomes.append({"name": "test_marsh", "areas": ["tower"]})
	generator.areas.append({"name": "tower", "region": "Tower {area}", "from": "dungeon", "obstacles": 1})
	generator.features.append({"kind": "fishing", "area": "tower", "in_each": true, "location": "Tower {area} Fish {n}", "first_id": 30000,
		"free_percent": 0, "obstacle_percent": 50, "obstacles": 1, "option": {"name": "fish", "range": [1, 9], "default": 4}})
	var plan := generator.generate(3)
	var fishing: Array = plan.locations.filter(func(location: Dictionary) -> bool: return location.kind == "fishing")
	_expect(fishing.size(), 4, "locations of a new kind")
	_expect(plan.regions[-1].biome, "test_marsh", "biome of the new area")


func test_playing_a_premade_world_alone():
	await _restart()
	_session().console.execute("play_world placeholder 7 gemstones_required=2")
	await _wait(5)
	var run := _session().run
	_expect(run.goal, {"item": "Gemstone", "count": 2}, "goal")
	_expect(_player().spellbook.known.size(), run.received.size(), "spells known from the start")
	var before := run.received.size()
	await _take("Field/GoldenScale1")
	_expect(run.received.size(), before + 1, "items after taking one")
	_expect(run.received[-1], run.item_at(1), "the item that was placed there")
	for location in run.plan.locations: _session().check(location.id)
	_expect(run.is_goal_reached(_session().items), true, "goal reached at the end")
	_expect(_player().spellbook.known.size(), Spellbook.load_all().size(), "known spells at the end")
	var spells := _player().spellbook.known.size()
	_session().run = null
	_session().console.execute("resume")
	await _wait(5)
	_expect(_session().run.checked.size(), _session().run.plan.locations.size(), "checked locations after resuming")
	_expect(_player().spellbook.known.size(), spells, "known spells after resuming")
	await _end()


func test_generating_a_world_alone():
	await _restart()
	_session().console.execute("new_world 42 biomes=cave dungeon_count=2 goal=trinkets")
	await _wait(5)
	var plan := _session().run.plan
	_expect(plan, WorldGenerator.new().generate(42, {"biomes": ["cave"], "dungeon_count": 2}), "the world of the seed")
	_expect(_session().run.goal.item, "Trinket", "goal")
	_session().console.execute("save_world mine")
	_session().console.execute("play_world mine 1")
	await _wait(5)
	_expect(_session().run.plan.locations, plan.locations, "locations of the saved world")
	var run := _session().run
	for wrong in ["biomes=moon", "dungeon_count=99", "nothing=1", "goal=", "word"]: _session().console.execute("new_world " + wrong)
	_expect(_session().run, run, "the run after wrong options")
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
	var run := WorldRun.new()
	run.seed_name = "test"
	run.slot = "Tester"
	run.plan = SaveFile.whole_numbers(_json(HOME + "/worlds/placeholder.json"))
	run.goal = {"item": "Gemstone", "count": 3}
	run.received = received
	run.checked = checked
	run.save()
	_session().start(run)
	await _wait(5)


func _end():
	_session().run = null
	await _restart()


func _take(path: String):
	var thing := _thing(path) as Body
	_player().teleport(thing.global_position, thing.elevation)
	await _wait(10)
	_expect(_thing(path), null, path + " after touching it")


func _thing(path: String) -> Node:
	return current_scene.world.find(NodePath(path))


func _player() -> Player:
	return current_scene.player


func _session() -> RunSession:
	return root.get_node("RunSession")


func _json(file: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(file))
