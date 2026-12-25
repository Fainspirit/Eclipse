@abstract class_name TestCase extends SceneTree

# Base for test scripts: runs every test_* function, prints each failure and a result, and
# exits with 1 if anything failed. Options after `--`: --shots=<folder> saves screenshots
# (not headless), --only=<text> runs the tests with that in their name

const PLAYER = preload("res://player/player.tscn")
const SLIME = preload("res://enemies/placeholder_slime.tscn")
const BAT = preload("res://enemies/placeholder_bat.tscn")

# The empty space made by _open_space, with the player at the left, facing right
var space: Space
var player: Player

var _failures := 0
var _shots_folder := ""
var _only := ""


func _initialize() -> void:
	GameSaver.file = "" # Never the player's
	Settings.file = ""
	TitleScreen.is_wanted = false
	Fanfare.is_wanted = false
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--shots="): _shots_folder = argument.trim_prefix("--shots=")
		if argument.begins_with("--only="): _only = argument.trim_prefix("--only=")
	AudioServer.set_bus_mute(0, true)
	_run.call_deferred()


func _run():
	var count := 0
	for method in get_script().get_script_method_list():
		if not method.name.begins_with("test_") or (_only and not method.name.contains(_only)): continue
		count += 1
		var failures_before := _failures
		await call(method.name)
		if _failures > failures_before: print("  in ", method.name)
	print("%d tests, %d failures" % [count, _failures])
	await _stop_sounds()
	quit(1 if _failures or count == 0 else 0)


# What still plays when the game quits counts as leaked
func _stop_sounds():
	for child in root.get_children(): if child is AudioStreamPlayer: child.free()
	for i in 10: await process_frame
	OS.delay_msec(100) # The sound thread lets go of them a little later
	await process_frame


func _open_space():
	if space: space.free()
	space = Space.new()
	space.size = Vector2(960, 320)
	root.add_child(space)
	player = PLAYER.instantiate()
	player.position = Vector2(80, 176)
	player.facing = Vector2.RIGHT
	space.admit(player)
	await _wait(3)


func _add(scene: PackedScene, x: float, y := 176.0, elevation := INF) -> Body:
	var body: Body = scene.instantiate()
	body.position = Vector2(x, y)
	space.admit(body, elevation)
	body.set_home()
	return body


# A slime that stays where it is
func _add_calm_slime(x: float, y := 176.0) -> Enemy:
	var slime: Enemy = _add(SLIME, x, y)
	slime.speed = 0.0
	return slime


func _object(object_name: String) -> PackedScene:
	var file := "res://%s/placeholder_" + object_name + ".tscn"
	return load(file % ("objects" if ResourceLoader.exists(file % "objects") else "people"))


func _fill(ground: Space.Ground, x: int, y: int, width: int, height: int):
	for row in height:
		for column in width: space.set_ground(Vector2i(x + column, y + row), ground)


func _raise(level: int, x: int, y: int, width: int, height: int):
	for row in height:
		for column in width: space.set_level(Vector2i(x + column, y + row), level)


func _hold(actions: Array[StringName], ticks: int):
	for action in actions: Input.action_press(action)
	await _wait(ticks)
	for action in actions: Input.action_release(action)
	await _wait(1)


func _wait(ticks: int):
	for i in ticks: await physics_frame


# Presses a button for a moment while a menu or a dialog is open
func _press_in_menu(action: StringName):
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	Input.parse_input_event(event)
	for i in 2: await process_frame
	event = event.duplicate()
	event.pressed = false
	Input.parse_input_event(event)
	for i in 4: await process_frame


# Skips to the end of what is said, and picks the answer with that number
func _answer(number := 0):
	await _press_in_menu(&"grab")
	for i in number: await _press_in_menu(&"move_down")
	await _press_in_menu(&"grab")


func _save_shot(shot_name: String):
	if not _shots_folder: return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(_shots_folder.path_join(shot_name + ".png"))
	await _wait(1) # Back in step with the physics ticks


# Also makes those that nothing has needed so far
func _all_rooms(world: World) -> Array[Room]:
	var rooms: Array[Room] = []
	for room in world.all_rooms(): rooms.append(world.room_named(room.name))
	return rooms


# Skips hidden folders
func _files_in(folder: String) -> PackedStringArray:
	var files: PackedStringArray
	for file in DirAccess.get_files_at(folder): files.append(folder.path_join(file))
	for sub_folder in DirAccess.get_directories_at(folder):
		if not sub_folder.begins_with("."): files.append_array(_files_in(folder.path_join(sub_folder)))
	return files


func _expect_near(actual: float, expected: float, what: String, tolerance := 0.1):
	if absf(actual - expected) > tolerance: _expect(actual, expected, what)


func _expect(actual: Variant, expected: Variant, what: String):
	if actual == expected: return
	_failures += 1
	print("FAILED: %s: got %s, expected %s" % [what, actual, expected])
