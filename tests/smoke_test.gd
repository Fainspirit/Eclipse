extends SceneTree
## Plays the game through button presses. Options after `--`: --shots=<folder> (not headless).

const MAIN := "res://game/main.tscn"

var _failures := 0
var _shots := ""

func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shots="): _shots = arg.trim_prefix("--shots=")
	AudioServer.set_bus_mute(0, true)
	_run.call_deferred()

func _run() -> void:
	seed(1)
	_framework_is_independent()
	await _walking()
	await _rooms()
	await _enemy_stays_in_room()
	await _fighting()
	await _getting_hurt()
	print("FAILED: %d" % _failures if _failures else "All passed")
	quit(1 if _failures else 0)

# --- Tests ---

func _framework_is_independent() -> void:
	var pending := ["res://framework"]
	var scripts := 0
	while not pending.is_empty():
		var dir: String = pending.pop_back()
		for sub in DirAccess.get_directories_at(dir): pending.append(dir.path_join(sub))
		for file in DirAccess.get_files_at(dir):
			if file.get_extension() == "uid": continue
			scripts += 1
			var path := dir.path_join(file)
			_check(not FileAccess.get_file_as_string(path).contains("res://game"), path + " doesn't refer to the game")
	_check(scripts > 0, "framework files were found")

func _walking() -> void:
	await _restart()
	await _shot("start")
	var before := _player().global_position
	await _hold([&"move_right"], 30)
	var straight := _player().global_position.distance_to(before)
	_check(is_equal_approx(straight, 40.0), "walks 40 px in half a second (%s)" % straight)
	await _hold([&"move_left"], 90)
	_check(_player().global_position.x > 16 and _player().global_position.x < 24, "the wall stops the player")
	before = _player().global_position
	await _hold([&"move_right", &"move_down"], 30)
	var diagonal := _player().global_position.distance_to(before)
	_check(absf(diagonal - straight) < 0.5, "diagonals aren't faster (%s)" % diagonal)

func _rooms() -> void:
	await _restart()
	var den: Room = _world().get_node("SlimeDen")
	_check(not den.can_process(), "other rooms are paused")
	_player().global_position = Vector2(300, 80)
	Input.action_press(&"move_right")
	await _ticks(25)
	_check(_world().is_scrolling, "crossing the edge scrolls")
	await _shot("scrolling")
	await _ticks(20)
	Input.action_release(&"move_right")
	await _ticks(2)
	_check(_world().current_room == den and den.can_process(), "the next room runs")
	_check(_world().camera.global_position == Vector2(320, -20), "the camera shows the next room")
	await _shot("slime_den")
	_player().global_position = Vector2(330, 80)
	await _hold([&"move_left"], 60)
	await _ticks(20)
	_check(_world().current_room.name == &"Start", "you can go back")
	_check(not den.can_process(), "the room left behind is paused")

func _enemy_stays_in_room() -> void:
	await _enter_den()
	var slime := _slime()
	_player().global_position = Vector2(620, 24)
	slime.global_position = Vector2(332, 80)
	var mover: Mover = slime.get_node("Mover")
	for i in 5:
		mover.push(Vector2.LEFT * 300)
		await _ticks(10)
	_check(_world().get_node("SlimeDen").bounds().has_point(slime.global_position), "enemies can't leave their room")

func _fighting() -> void:
	await _enter_den()
	var slime := _slime()
	var health: Health = slime.get_node("Health")
	await _face_slime(slime)
	await _press_attack()
	await _ticks(2)
	await _shot("attack")
	await _ticks(28)
	_check(health.current == 2, "a swing hits once (%d left)" % health.current)
	_check(slime.global_position.x - _player().global_position.x > 25, "a hit knocks back")
	for i in 2:
		await _face_slime(slime)
		await _press_attack()
		await _ticks(30)
	_check(not is_instance_valid(slime), "three hits kill a slime")

func _getting_hurt() -> void:
	await _enter_den()
	var health: Health = _player().get_node("Health")
	_slime().global_position = _player().global_position + Vector2(8, 0)
	var before := _player().global_position
	await _ticks(20)
	_check(health.current == 4, "touching a slime hurts once (%d left)" % health.current)
	_check(_player().global_position.x < before.x - 8, "and pushes the player away")
	await _shot("hurt")
	var old_scene := current_scene
	health.damage(99)
	await _ticks(5)
	_check(current_scene != null and current_scene != old_scene, "dying restarts the game")
	_check(_player().get_node("Health").current == 5, "with full health")

# --- Helpers ---

func _world() -> World:
	return current_scene.get_node("World")

func _player() -> CharacterBody2D:
	return _world().player

func _slime() -> CharacterBody2D:
	return _world().get_node("SlimeDen/Slime")

func _restart() -> void:
	change_scene_to_file(MAIN)
	await _ticks(5)

func _enter_den() -> void:
	await _restart()
	_player().global_position = Vector2(400, 40)
	await _ticks(40)

## Puts the player left of the slime, facing it, once the slime can be hurt again.
func _face_slime(slime: Node2D) -> void:
	slime.global_position = Vector2(500, 40)
	_player().global_position = Vector2(480, 40)
	_player().get_node("Mover").facing = Vector2.RIGHT
	await _ticks(2)

func _press_attack() -> void:
	await _hold([&"attack"], 2)

func _hold(actions: Array[StringName], ticks: int) -> void:
	for a in actions: Input.action_press(a)
	await _ticks(ticks)
	for a in actions: Input.action_release(a)
	await _ticks(1)

func _ticks(count: int) -> void:
	for i in count: await physics_frame

func _shot(shot_name: String) -> void:
	if _shots.is_empty(): return
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(_shots.path_join(shot_name + ".png"))
	await _ticks(1) # back in step with the physics ticks

func _check(ok: bool, what: String) -> void:
	print("ok    " if ok else "FAIL  ", what)
	if not ok: _failures += 1
