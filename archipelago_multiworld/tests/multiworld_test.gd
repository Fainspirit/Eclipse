extends TestCase

# RANDOM generation: a test of it.
#
# Checks the connection between runs and Archipelago. test_live only runs through live_test.py

const MAIN = "res://main/main.tscn"
const HOME = "res://world/generator"
const ERUPT = 9
const SCALE = 3001


func _run():
	WorldRun.folder = "user://test_runs_%d" % OS.get_process_id()
	await super()


func _finalize() -> void:
	if not DirAccess.dir_exists_absolute(WorldRun.folder): return
	for file in _files_in(WorldRun.folder): DirAccess.remove_absolute(file)
	for sub_folder in ["runs", "worlds", ""]: DirAccess.remove_absolute(WorldRun.folder.path_join(sub_folder))


func test_items_arrive_once():
	await _begin([ERUPT], [])
	_multiworld().client._is_joined = true
	_multiworld()._on_items_received(0, [ERUPT, SCALE] as Array[int])
	_multiworld()._on_items_received(2, [SCALE] as Array[int])
	_multiworld()._on_items_received(0, [ERUPT, SCALE, SCALE] as Array[int])
	_expect(_player().scales, 2, "golden scales")
	_expect(_session().run.received.size(), 3, "received items")
	await _end()


func test_news_shows_for_a_moment():
	await _begin([], [])
	var client := _multiworld().client
	var news := _session().news
	client._read_command({"cmd": "PrintJSON", "type": "Join", "data": [{"text": "Dragon has joined."}]})
	client._read_command({"cmd": "PrintJSON", "type": "Tutorial", "data": [{"text": "You can use !help."}]})
	_expect("Dragon has joined." in news.texts(), true, "news on the screen")
	_expect("You can use !help." in news.texts(), false, "help on the screen")
	_session().restart()
	await _wait(5)
	_expect("Dragon has joined." in news.texts(), true, "news after a restart")
	for i in 4: _session().announce("Someone found their Golden Scale in the Eastern Ruins, behind the third wall")
	_expect(news.texts().size(), 4, "lines at once")
	_expect("Dragon has joined." in news.texts(), false, "the oldest line")
	await _wait(5)
	await _save_shot("news")
	await _wait(ceili((NewsFeed.SECONDS + NewsFeed.FADE_SECONDS) * 60) + 10)
	_expect(news.texts().size(), 0, "lines after a while")
	await _end()


# The server says what lies where
func test_wares_have_names():
	await _begin([], [])
	var run := _session().run
	run.hints = {"spells": {}, "places": {"1": {"item": "Stop", "player": ""}, "2": {"item": "Hookshot", "player": "Link"}}}
	var ware: ShopWare = load("res://people/placeholder_shop_ware.tscn").instantiate()
	current_scene.world.current_room.admit(ware)
	_session()._show_ware(ware, 1)
	_expect(ware.title, "Stop", "her own item")
	_expect(ware.picture, RunItems.new().picture_of(RunItems.new().id_of("Stop")), "its picture")
	_session()._show_ware(ware, 2)
	_expect(ware.title, "Hookshot, for Link", "someone else's")
	await _end()


# --- With a server ---


# Checks every location of each world over two connections, and reaches the goal
func test_live():
	var address := ""
	for argument in OS.get_cmdline_user_args(): if argument.begins_with("--server="): address = argument.trim_prefix("--server=")
	if not address: return
	for slot in ["Pre", "Old", "Gen"]:
		await _restart()
		_session().console.execute("connect %s %s" % [address, slot])
		await _until(func() -> bool: return _session().run != null and _multiworld().client.is_joined(), slot + " joins")
		if not _session().run: return
		await _wait(30)
		if slot == "Pre":
			_expect(_player().spellbook.known.size() > 0, true, "spells known from the start")
			await _take("Field/GoldenScale1")
		elif slot == "Old": _expect(_session().run.plan.locations.all(func(location: Dictionary) -> bool: return _session()._thing_at(location) != null), true, "every location is in the game")
		var ids: Array = _session().run.plan.locations.map(func(location: Dictionary) -> int: return location.id)
		_multiworld().client.close()
		for id in ids.slice(0, 5): _session().check(id) # While away
		_session().console.execute("resume")
		await _until(func() -> bool: return _multiworld().client.is_joined(), slot + " joins again")
		await _wait(30)
		for id in ids: _session().check(id)
		await _until(func() -> bool: return _multiworld()._is_goal_told, slot + " reaches the goal")
		var known := _session().run.received.filter(func(id: int) -> bool: return id < 1000) # Spells
		if slot == "Gen": _expect(known.size(), Spellbook.load_all().size(), "Gen's spells once all worlds are empty")
		_expect(_player().spellbook.known.size(), known.size(), slot + " knows them")
		await _save_shot("multiworld_" + slot)
		_session().console.toggle()
		_session().console.execute("status")
		await _wait(5)
		await _save_shot("multiworld_console_" + slot)
		_session().console.toggle()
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
	run.server = "ws://localhost:1" # Nothing answers there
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
	_multiworld().client.close()
	_session().run = null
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
	return current_scene.world.find(NodePath(path))


func _player() -> Player:
	return current_scene.player


func _session() -> RunSession:
	return root.get_node("RunSession")


func _multiworld() -> Multiworld:
	return root.get_node("RunSession/Multiworld")


func _json(file: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(file))
