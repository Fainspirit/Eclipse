extends SceneTree

# Checks the rules in DESIGN.md by playing the game through button presses, plus that every
# data file loads. Options after `--`: --shots=<folder> saves screenshots (not headless)

const MAIN = "res://main/main.tscn"

var _failures := 0
var _shots_folder := ""


func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--shots="): _shots_folder = argument.trim_prefix("--shots=")
	AudioServer.set_bus_mute(0, true)
	_run.call_deferred()


func _run():
	var count := 0
	for method in get_script().get_script_method_list():
		if not method.name.begins_with("test_"): continue
		count += 1
		await call(method.name)
	print("%d tests, %d failures" % [count, _failures])
	quit(1 if _failures else 0)


# --- Files ---


func test_data_files_are_valid():
	for path in _files_in("res://"):
		if path.get_extension() not in ["tres", "tscn"]: continue
		var resource := load(path)
		_expect(resource != null, true, path + " loads")
		if resource is AttackData: _expect(resource.damage >= 0, true, path + " has valid damage")
		if resource is PackedScene:
			var scene: Node = resource.instantiate()
			_expect(scene != null, true, path + " can be created")
			if scene: scene.free()


func test_shared_does_not_refer_to_features():
	for path in _files_in("res://shared"):
		if path.get_extension() == "uid": continue
		_expect(FileAccess.get_file_as_string(path).contains("res://"), false, path + " refers to a feature")


# --- Walking ---


func test_walking_speed():
	await _restart()
	await _save_shot("start")
	var before := _player().global_position
	await _hold([&"move_right"], 30)
	_expect_near(_player().global_position.distance_to(before), 40.0, "pixels walked in half a second")
	before = _player().global_position
	await _hold([&"move_right", &"move_down"], 30)
	_expect_near(_player().global_position.distance_to(before), 40.0, "pixels walked diagonally")


func test_walls_stop_the_player():
	await _restart()
	await _hold([&"move_left"], 90)
	_expect(roundf(_player().global_position.x), 21.0, "x position against the left wall")


func test_facing_keeps_until_the_player_turns():
	await _restart()
	Input.action_press(&"move_right")
	await _wait(5)
	await _hold([&"move_down"], 5)
	_expect(_player().facing, Vector2.RIGHT, "facing after adding a second direction")
	Input.action_release(&"move_right")
	await _hold([&"move_down"], 5)
	_expect(_player().facing, Vector2.DOWN, "facing after only walking down")


# --- Rooms ---


func test_scrolling_between_rooms():
	await _restart()
	var den := _den()
	_expect(den.can_process(), false, "the other room runs")
	_player().global_position = Vector2(300, 80)
	Input.action_press(&"move_right")
	await _wait(25)
	_expect(_world().is_scrolling, true, "crossing the edge scrolls")
	await _save_shot("scrolling")
	await _wait(20)
	Input.action_release(&"move_right")
	await _wait(2)
	_expect(_world().current_room, den, "current room after scrolling")
	_expect(den.can_process(), true, "the entered room runs")
	_expect(_world().camera.global_position, Vector2(320, -20), "camera position in the second room")
	await _save_shot("second_room")
	_player().global_position = Vector2(330, 80)
	await _hold([&"move_left"], 60)
	await _wait(20)
	_expect(_world().current_room.name, &"Start", "current room after going back")
	_expect(den.can_process(), false, "the room left behind runs")


func test_enemies_stay_in_their_room():
	await _enter_den()
	var slime := _slime()
	_player().global_position = Vector2(620, 24)
	slime.global_position = Vector2(332, 80)
	for i in 5:
		slime.push(Vector2.LEFT * 300)
		await _wait(10)
	_expect(_den().bounds().has_point(slime.global_position), true, "the slime is inside its room")


# --- Fighting ---


func test_three_swings_kill_a_slime():
	await _enter_den()
	var slime := _slime()
	await _swing_at(slime)
	await _save_shot("attack")
	await _wait(28)
	_expect(slime.health.current, 2, "slime health after one swing")
	_expect(slime.global_position.x - _player().global_position.x > 25, true, "the slime is knocked back")
	for i in 2:
		await _swing_at(slime)
		await _wait(28)
	_expect(is_instance_valid(slime), false, "the slime exists after three swings")


func test_touching_a_slime_hurts():
	await _enter_den()
	_slime().global_position = _player().global_position + Vector2(8, 0)
	var before := _player().global_position
	await _wait(20)
	_expect(_player().health.current, 4, "player health after touching a slime")
	_expect(_player().global_position.x < before.x - 8, true, "the player is knocked back")
	_expect(current_scene.hud.health, 4, "full hearts shown")
	await _save_shot("hurt")


func test_dying_restarts_the_game():
	await _restart()
	_player().health.damage(99)
	var old_scene := current_scene.get_instance_id()
	await _wait(5)
	_expect(current_scene.get_instance_id() != old_scene, true, "the main scene is new")
	_expect(_player().health.current, 5, "player health after restarting")


# --- Helpers ---


func _world() -> World:
	return current_scene.get_node("World")


func _player() -> Actor:
	return current_scene.player


func _den() -> Room:
	return _world().get_node("SlimeDen")


func _slime() -> Enemy:
	return _den().get_node("Slime")


func _restart():
	change_scene_to_file(MAIN)
	await _wait(5)


func _enter_den():
	await _restart()
	_player().global_position = Vector2(400, 40)
	await _wait(40)


# Leaves the sword in mid-swing
func _swing_at(slime: Enemy):
	slime.global_position = Vector2(500, 40)
	_player().global_position = Vector2(480, 40)
	_player().facing = Vector2.RIGHT
	await _wait(2)
	await _hold([&"attack"], 4)


func _hold(actions: Array[StringName], ticks: int):
	for action in actions: Input.action_press(action)
	await _wait(ticks)
	for action in actions: Input.action_release(action)
	await _wait(1)


func _wait(ticks: int):
	for i in ticks: await physics_frame


func _save_shot(shot_name: String):
	if not _shots_folder: return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(_shots_folder.path_join(shot_name + ".png"))
	await _wait(1) # Back in step with the physics ticks


# Skips hidden folders
func _files_in(folder: String) -> PackedStringArray:
	var files: PackedStringArray
	for file in DirAccess.get_files_at(folder): files.append(folder.path_join(file))
	for sub_folder in DirAccess.get_directories_at(folder):
		if not sub_folder.begins_with("."): files.append_array(_files_in(folder.path_join(sub_folder)))
	return files


func _expect_near(actual: float, expected: float, what: String):
	_expect(snappedf(actual, 0.1), expected, what)


func _expect(actual: Variant, expected: Variant, what: String):
	if actual == expected: return
	_failures += 1
	print("FAILED: %s: got %s, expected %s" % [what, actual, expected])
