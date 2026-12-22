extends TestCase

# Plays the real game through button presses, and checks that every data file loads

const MAIN = "res://main/main.tscn"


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
			if scene is Body: _expect(scene.visual.texture != null, true, path + " has a picture")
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
	_player().global_position.y = 40.0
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


func test_every_room_can_be_entered():
	await _restart()
	for room in _world().get_children():
		if room is not Room: continue
		_expect(room.has_cell(Vector2i.ZERO), true, room.name + " has cells")
	_player().global_position = Vector2(10, 80)
	await _hold([&"move_left"], 20)
	await _wait(40)
	_expect(_world().current_room.name, &"Heights", "room to the west")
	_player().teleport(Vector2(-310 + 40, 40), 48.0)
	await _wait(40)
	await _save_shot("heights")
	_player().teleport(Vector2(-200, 124), 40.0)
	await _wait(40)
	await _save_shot("bridge")
	_player().global_position = Vector2(-310, 80)
	await _hold([&"move_left"], 20)
	await _wait(40)
	_expect(_world().current_room.name, &"Cave", "room further west")
	_player().spellbook.cast(load("res://spells/data/light.tres"), _player())
	await _wait(5)
	await _save_shot("cave")
	await _restart()
	_player().global_position = Vector2(160, 150)
	await _hold([&"move_down"], 20)
	await _wait(40)
	_expect(_world().current_room.name, &"SpellLab", "room to the south")
	await _save_shot("lab")
	_player().global_position = Vector2(440, 330)
	_player().spellbook.cast(load("res://spells/data/barrier.tres"), _player())
	await _wait(5)
	await _save_shot("lab_south_east")


func test_menu_readies_spells():
	await _restart()
	await _press_in_menu(&"menu")
	_expect(paused, true, "the menu pauses the game")
	await _save_shot("menu")
	var last: SpellIcon = current_scene.spell_menu.grid.get_children().back()
	last.grab_focus()
	await _press_in_menu(&"spell_2")
	_expect(_player().spellbook.slots[1], last.spell, "spell on the second button")
	_expect(current_scene.hud.spell_icons[1].spell, last.spell, "spell shown for the second button")
	await _press_in_menu(&"menu")
	_expect(paused, false, "closing the menu goes on")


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
	slime.global_position = Vector2(500, 80)
	_player().global_position = Vector2(480, 80)
	_player().facing = Vector2.RIGHT
	await _wait(2)
	await _hold([&"attack"], 4)


func _press_in_menu(action: StringName):
	Input.action_press(action)
	await process_frame
	await process_frame
	Input.action_release(action)
	await process_frame
	await process_frame
