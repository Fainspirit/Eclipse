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
			_expect(resource.can_instantiate(), true, path + " can be created")
			var scene := _body_in(resource)
			if not scene: continue
			if scene.visual: _expect(scene.visual.texture != null or scene.visual.animations_folder != "", true, path + " has a picture")
			scene.free()


# Null when it is something else, such as a menu, which would leave its parts behind outside the tree
func _body_in(scene: PackedScene) -> Body:
	var state := scene.get_state()
	for i in state.get_node_property_count(0):
		var script := state.get_node_property_value(0, i) as Script if state.get_node_property_name(0, i) == &"script" else null
		while script:
			if script.get_global_name() == &"Body": return scene.instantiate()
			script = script.get_base_script()
	return null


func test_shared_does_not_refer_to_features():
	for path in _files_in("res://shared"):
		if path.get_extension() == "uid": continue
		_expect(FileAccess.get_file_as_string(path).replace("res://assets/", "").contains("res://"), false, path + " refers to a feature")


# --- Walking ---


func test_walking_speed():
	await _restart()
	await _save_shot("start")
	var before := _player().global_position
	await _hold([&"move_right"], 30)
	_expect_near(_player().global_position.distance_to(before), 80.0, "pixels walked in half a second")
	before = _player().global_position
	await _hold([&"move_right", &"move_down"], 30)
	_expect_near(_player().global_position.distance_to(before), 80.0, "pixels walked diagonally")


func test_walls_stop_the_player():
	await _restart()
	_player().global_position = Vector2(320, 500)
	await _hold([&"move_left"], 200)
	var cell := _world().current_room.cell_at(_player().global_position)
	_expect(_world().current_room.ground_at(cell + Vector2i.LEFT), Space.Ground.WALL, "ground to the left after walking there")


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


func test_camera_follows_the_player():
	await _restart()
	_player().teleport(Vector2(800, 660), 0.0)
	await _wait(2)
	_expect(_world().camera.global_position, Vector2(560, 480), "camera position in the middle of a room")
	_player().teleport(Vector2(1480, 224), 96.0)
	await _wait(60)
	_expect(_world().camera.global_position.y, 0.0, "camera's y position at the top of a room")
	await _save_shot("hills")
	_player().teleport(Vector2(1040, 680), 0.0)
	await _wait(60)
	await _save_shot("river")
	_player().teleport(Vector2(400, 240), 32.0)
	await _wait(60)
	await _save_shot("lookout")
	_player().teleport(Vector2(-864, 464), 64.0)
	await _wait(100)
	_expect(_world().camera.global_position.y, 220.0, "camera's y position on high ground")


func test_enemies_come_back_with_the_area():
	await _restart()
	var field := _room("Field")
	var living := field._living.size()
	_expect(living > 1, true, "enemies in the field")
	field.get_node(NodePath(field._living[0])).queue_free()
	var hurt: Enemy = field.get_node(NodePath(field._living[1]))
	hurt.health.damage(1)
	await _walk_out(Vector2(20, 656), &"move_left", "Cave")
	_expect(field._living.filter(field._is_gone).size(), 0, "enemies missing in another area")
	_expect(hurt.health.current, hurt.health.maximum, "health of one that was hurt")
	# In the same one they stay gone
	field.area = "test"
	_room("Cave").area = "test"
	field.get_node(NodePath(field._living[0])).queue_free()
	await _hold([&"move_right"], 60)
	await _wait(20)
	_expect(_world().current_room, field, "room after going back")
	_expect(field._living.filter(field._is_gone).size(), 1, "enemies missing in the same area")


func test_camera_moves_evenly():
	await _restart()
	_player().teleport(Vector2(800, 660), 0.0)
	await _wait(2)
	Input.action_press(&"move_right")
	await _wait(3)
	for i in 10:
		var before := _world().camera.global_position.x
		await _wait(1)
		_expect_near(_world().camera.global_position.x - before, _player().speed / 60.0, "pixels the camera moves each tick", 0.01)
	Input.action_release(&"move_right")


func test_scrolling_between_rooms():
	await _restart()
	var cave := _room("Cave")
	_expect(cave.can_process(), false, "the other room runs")
	_player().global_position = Vector2(24, 656)
	Input.action_press(&"move_left")
	await _wait(25)
	_expect(_world().is_scrolling, true, "crossing the edge scrolls")
	await _save_shot("scrolling")
	await _wait(20)
	Input.action_release(&"move_left")
	await _wait(2)
	_expect(_world().current_room, cave, "current room after scrolling")
	_expect(cave.can_process(), true, "the entered room runs")
	_expect(_world().camera.global_position, Vector2(-480, 476), "camera position in the second room")
	await _hold([&"move_right"], 60)
	await _wait(20)
	_expect(_world().current_room.name, &"Field", "current room after going back")
	_expect(cave.can_process(), false, "the room left behind runs")


func test_carried_things_stay_in_their_room():
	await _restart()
	var crate: Body = _room("Field").get_node("Crate")
	var home := crate.global_position
	_player().pick_up(crate)
	await _walk_out(Vector2(20, 656), &"move_left", "Cave")
	_expect(crate.is_carried(), false, "the crate is carried into another room")
	_expect(crate.global_position, home, "position of the crate left behind")


func test_player_never_leaves_the_view():
	await _restart()
	_player().global_position = Vector2(80, 656)
	Input.action_press(&"move_left")
	var closest := INF
	for i in 60:
		await _wait(1)
		if _world().is_scrolling: break
		closest = minf(closest, _player().global_position.x)
	Input.action_release(&"move_left")
	_expect(_world().is_scrolling, true, "the view scrolls")
	_expect(closest >= 13.0, true, "all of the player is in view before that")
	await _wait(40)
	_expect(_world().current_room.bounds().grow(-30.0).has_point(_player().global_position), true, "all of the player is in view after that")


func test_every_room_can_be_entered():
	await _restart()
	await _walk_out(Vector2(320, 1260), &"move_down", "SpellLab")
	await _save_shot("lab")
	_player().spellbook.cast(load("res://spells/data/block.tres"), _player())
	_player().global_position = Vector2(880, 1620)
	await _wait(5)
	await _save_shot("lab_south_east")
	await _restart()
	await _walk_out(Vector2(20, 656), &"move_left", "Cave")
	await _save_shot("cave")
	for spot: Vector3 in [Vector3(-1120, 528, 64), Vector3(-400, 260, 0), Vector3(-840, 1200, 0), Vector3(-1400, 300, 0)]:
		_player().teleport(Vector2(spot.x, spot.y), spot.z)
		await _wait(60)
		await _save_shot("cave_%d" % -spot.x)
	await _walk_out(Vector2(-1900, 672), &"move_left", "DeepCave")
	_player().spellbook.cast(load("res://spells/data/light.tres"), _player())
	await _wait(5)
	await _save_shot("deep_cave")


func test_broken_objects_come_back():
	await _restart()
	await _walk_out(Vector2(320, 1260), &"move_down", "SpellLab")
	var lab := _room("SpellLab")
	var start: Vector2 = lab.get_node("Crate").global_position
	lab.get_node("Crate").global_position += Vector2(64, 0)
	for thing: String in ["Crate", "Crate", "IronCrate", "CrackedRock"]: lab.get_node(thing).touch(Element.Kind.BLAST)
	await _wait(2)
	_expect(lab.has_node("Crate"), false, "the crate is left after a blast")
	for i in 2:
		await _walk_out(lab.global_position + Vector2(320, 24), &"move_up", "Field")
		_expect(lab.has_node("Crate") and lab.has_node("IronCrate"), true, "the boxes are back")
		_expect(lab.get_node("Crate").global_position, start, "position of the new crate")
		_expect(lab.has_node("CrackedRock"), false, "the cracked rock is back")
		await _walk_out(Vector2(320, 1260), &"move_down", "SpellLab")
		_expect(lab.get_node("Crate").space, lab, "space of the new crate")
		lab.get_node("Crate").touch(Element.Kind.BLAST)
		await _wait(2)


func test_room_edges_fit_together():
	await _restart()
	for room in _all_rooms(_world()):
		if room is not Room: continue
		for cell: Vector2i in room.cells_in(room.bounds()):
			if room.ground_at(cell) == Space.Ground.WALL: continue
			for side: Vector2i in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
				if room.has_cell(cell + side): continue
				var beside: Vector2 = room.center_of(cell + side)
				var next := _world().room_at(beside)
				var place := "%s %s" % [room.name, cell]
				if room.ground_at(cell) == Space.Ground.WATER and not next: continue # The river's source
				_expect(next != null, true, place + " leads to a room")
				if next: _expect(next.ground_at(next.cell_at(beside)), Space.Ground.FLOOR, "ground past " + place)
				if next: _expect(room.level_at(cell) + next.level_at(next.cell_at(beside)), 0, "levels at " + place)


func test_nothing_starts_inside_a_wall():
	await _restart()
	for room in _all_rooms(_world()):
		if room is not Room: continue
		for body: Body in room.bodies:
			_expect(room.ground_at(room.cell_at(body.global_position)) != Space.Ground.WALL, true, "%s in %s stands free" % [body.name, room.name])


# The front of rock is two cells tall, so thinner walls look like steps of the wrong height
func test_walls_are_tall_enough():
	await _restart()
	for room in _all_rooms(_world()):
		if room is not Room or room.trees: continue
		var last: int = int(room.size.y / Space.TILE) - 1
		for x in int(room.size.x / Space.TILE):
			var tall := 0
			for y in last + 1:
				if room.ground_at(Vector2i(x, y)) == Space.Ground.WALL:
					tall += 1
					continue
				if tall > 0 and tall < y: _expect(tall >= 3, true, "%s: height of the wall above %s" % [room.name, Vector2i(x, y)])
				tall = 0


func test_mouse_and_shift():
	await _restart()
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.position = Vector2(300, 200)
	await _press_event(click)
	_expect(_animation(), "swing", "animation after a click")
	await _wait(30)
	var shift := InputEventKey.new()
	shift.physical_keycode = KEY_SHIFT
	await _press_event(shift)
	_expect(_player().is_rolling(), true, "Shift rolls")
	await _wait(30)
	Input.action_press(&"move_right")
	await _wait(30)
	await _press_event(shift)
	_expect(_player().is_rolling(), true, "Shift rolls while walking")
	Input.action_release(&"move_right")
	await _wait(30)


func test_menu_and_quick_swap_keys():
	await _restart()
	var slots: Array = _player().spellbook.slots
	for key: Key in [KEY_Q, KEY_R]:
		var before: Array = slots.duplicate()
		await _press_key(key)
		var changed := 0 if key == KEY_Q else 1
		_expect(slots[changed] != before[changed], true, "%s swaps its spell" % OS.get_keycode_string(key))
		_expect(slots[1 - changed], before[1 - changed], "the other spell")
	for key: Key in [KEY_SPACE, KEY_V]:
		await _press_key(key)
		_expect(_animation(), "cast", "animation after pressing " + OS.get_keycode_string(key))
		await _wait(40)
	await _press_key(KEY_E)
	_expect(paused, true, "E opens the menu")
	await _press_key(KEY_E)
	_expect(paused, false, "E closes the menu")


func test_a_thrown_box_lands_nearby():
	await _open_space()
	var crate := _add(_object("crate"), 110.0)
	player.facing = Vector2.RIGHT
	await _wait(2)
	player.pick_up(crate)
	await _wait(2)
	player._throw_ahead()
	await _wait(90)
	var cells := (crate.global_position.x - player.global_position.x) / Space.TILE
	_expect(cells > 3.0 and cells < 5.0, true, "a throw of %.1f tiles" % cells)
	space.free()


# Before its own first tick
func test_buried_things_are_hidden_at_once():
	await _restart()
	var room := _room("Cave")
	var block := _object("block").instantiate() as Body
	block.is_buried = true
	block.position = Vector2(320, 320)
	room.admit(block)
	_world()._put_player(Vector3(room.position.x + 320.0, room.position.y + 400.0, 0.0))
	_expect(room.visible, true, "the room is seen")
	_expect(block.visual._picture.visible, false, "the buried block is seen")
	_expect(room._mounds._sprites.has(block.get_instance_id()), true, "its mound")


func test_holding_quick_swap_picks_a_spell():
	await _restart()
	var picker: SpellPicker = current_scene.spell_picker
	var book: Spellbook = _player().spellbook
	var all := Spellbook.load_all()
	for slot in Spellbook.SLOTS:
		book.equip(0, all[0])
		book.equip(1, all[9])
		var other: Spell = book.slots[1 - slot]
		var action := &"next_spell_%d" % (slot + 1)
		Input.action_press(action)
		await _wait(20)
		_expect(picker.visible and paused, true, "holding opens it and pauses")
		await _save_shot("spell_picker_%d" % slot)
		await _press_in_menu(&"move_right")
		await _press_in_menu(&"move_down")
		await _press_in_menu(&"menu")
		_expect(current_scene.spell_menu.visible, false, "the menu over the picker")
		Input.action_release(action)
		await _wait(5)
		_expect(picker.visible or paused, false, "letting go closes it")
		_expect(book.slots[slot], all[9 if slot == 0 else 18], "the spell under the cursor, slot %d" % slot)
		_expect(book.slots[1 - slot], all[0] if slot == 0 else other, "the other slot, after slot %d" % slot)
	# Only known spells, also around the edges
	book.forget_all()
	for i in [2, 5, 26]: book.learn(all[i])
	book.equip(0, all[2])
	Input.action_press(&"next_spell_1")
	await _wait(20)
	for step: Array in [[&"move_right", 5], [&"move_right", 2], [&"move_left", 5], [&"move_left", 2], [&"move_down", 26], [&"move_down", 2]]:
		await _press_in_menu(step[0])
		_expect(picker._cursor, step[1], "cursor after " + step[0])
	Input.action_release(&"next_spell_1")
	await _wait(5)
	_expect(book.slots[0], all[2], "the same spell again")


func test_button_pictures_follow_the_device():
	await _restart()
	var picture: TextureRect = current_scene.hud.get_node("Button2")
	var keyboard := picture.texture
	var trigger := InputEventJoypadMotion.new()
	trigger.axis = JOY_AXIS_TRIGGER_RIGHT
	trigger.axis_value = 0.1
	Input.parse_input_event(trigger)
	await _wait(2)
	_expect(picture.texture, keyboard, "picture while a controller rests")
	var button := InputEventJoypadButton.new()
	button.button_index = JOY_BUTTON_Y
	await _press_event(button)
	_expect(picture.texture == keyboard, false, "a keyboard picture is shown with a controller")
	_expect(_animation(), "cast", "animation after pressing Y")
	await _save_shot("controller")
	await _press_key(KEY_SPACE)
	_expect(picture.texture, keyboard, "picture after going back to the keyboard")
	await _save_shot("keyboard")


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
	await _restart()
	var slime := _slime()
	slime.global_position = Vector2(24, 656)
	for i in 5:
		slime.push(Vector2.LEFT * 600)
		await _wait(10)
	_expect(_room("Field").bounds().has_point(slime.global_position), true, "the slime is inside its room")


# --- Pictures ---


func test_player_animations():
	await _restart()
	_expect(_animation(), "idle", "animation at the start")
	var frames: Array[int] = []
	Input.action_press(&"move_right")
	for i in 40:
		await _wait(1)
		if i > 2: _expect(_animation(), "walk", "animation while walking")
		if _frame() not in frames: frames.append(_frame())
	Input.action_release(&"move_right")
	_expect(frames.size(), 8, "different frames while walking")
	await _wait(2)
	await _hold([&"roll"], 8)
	_expect(_animation(), "roll", "animation while rolling")
	await _save_shot("roll")
	await _wait(40)
	await _hold([&"attack"], 3)
	_expect(_animation(), "swing", "animation while attacking")
	await _wait(20)
	await _hold([&"spell_1"], 3)
	_expect(_animation(), "cast", "animation while casting")
	await _wait(20)
	_expect(_animation(), "idle", "animation after casting")
	_player().teleport(Vector2(400, 880), 0.0) # Away from what the spell made
	var crate: Body = _room("Field").get_node("Crate")
	_player().pick_up(crate)
	await _wait(2)
	_expect(_animation(), "carry_idle", "animation while carrying")
	await _hold([&"move_right"], 10)
	await _save_shot("carry")
	_player().use_hands()
	await _wait(2)
	_player().teleport(crate.global_position - Vector2(32, 0), 0.0)
	Input.action_press(&"move_right")
	await _wait(12)
	_expect(_animation(), "push", "animation while pushing")
	await _save_shot("push")
	Input.action_release(&"move_right")


# Every frame of an animation has the same size, and directions have a row each
func test_animations_fit_their_frames():
	for path in _files_in("res://"):
		if path.get_extension() != "tscn": continue
		var scene := _body_in(load(path))
		if not scene: continue
		if scene.visual and scene.visual.animations_folder:
			var visual: BodyVisual = scene.visual
			_check_animations(visual, visual.animations_folder)
			if visual is PlayerVisual: _check_animations(visual, visual.sea_folder)
		scene.free()


func _check_animations(visual: BodyVisual, folder: String):
	var animations := visual._load_animations(folder)
	_expect(animations.has(visual.first_animation), true, folder + " has the first animation")
	for animation in animations:
		var size: Vector2i = animations[animation].get_size()
		_expect(size % visual.frame_size, Vector2i.ZERO, "%s: leftover pixels in %s" % [folder, animation])
		_expect(size.y / visual.frame_size.y in [1, 3], true, "%s: %s has one or three rows" % [folder, animation])


# --- Fighting ---


func test_three_swings_kill_a_slime():
	await _restart()
	var slime := _slime()
	await _swing_at(slime)
	await _save_shot("attack")
	await _wait(28)
	_expect(slime.health.current, 2, "slime health after one swing")
	_expect(slime.global_position.x - _player().global_position.x > 50, true, "the slime is knocked back")
	for i in 2:
		await _swing_at(slime)
		await _wait(28)
	_expect(is_instance_valid(slime), false, "the slime exists after three swings")


func test_touching_a_slime_hurts():
	await _restart()
	_slime().global_position = _player().global_position + Vector2(16, 0)
	var before := _player().global_position
	await _wait(20)
	_expect(_player().health.current, 4, "player health after touching a slime")
	_expect(_player().global_position.x < before.x - 16, true, "the player is knocked back")
	_expect(current_scene.hud.health, 4, "health shown")
	await _save_shot("hurt")


func test_dying_restarts_the_game():
	await _restart()
	_player().health.damage(99)
	var old_scene := current_scene.get_instance_id()
	var before := _player().global_position
	Input.action_press(&"move_right")
	await _wait(10)
	_expect(_animation(), "die", "animation while dying")
	for i in 5:
		await _save_shot("dying_%d" % i)
		await _wait(20)
	Input.action_release(&"move_right")
	_expect(_player().global_position, before, "position while dead")
	_expect(_slime().find_target(), null, "whom enemies chase")
	_expect(current_scene.get_instance_id(), old_scene, "the scene until it is over")
	await _wait(60)
	_expect(current_scene.dialog.is_open, true, "she is asked where to go on")
	await _save_shot("dead")
	await _answer()
	await _wait(10)
	_expect(current_scene.get_instance_id() != old_scene, true, "the main scene is new")
	_expect(_player().health.current, 5, "player health after restarting")
	_expect(_animation(), "idle", "animation after restarting")


# --- Chests ---


func test_chests_and_pedestals_give_once():
	await _restart()
	var chest := _room("Field").get_node("Chest1") as RewardHolder
	_player().teleport(chest.global_position + Vector2(0, 26), 0.0)
	_player().facing = Vector2.UP
	await _wait(5)
	await _save_shot("chest_closed")
	for i in 2:
		await _hold([&"grab"], 2)
		if i == 0:
			await _wait(18)
			await _save_shot("chest_opening")
			await _wait(30)
		_expect(chest.is_taken, true, "the chest is empty")
		_expect(_player().scales, 5, "golden scales from the chest")
		_expect(_player().carrying, null, "what she carries")
	await _save_shot("chest_open")
	var health := _player().health.maximum
	var pedestal := load("res://objects/placeholder_pedestal.tscn").instantiate() as RewardHolder
	pedestal.position = chest.position + Vector2(0, 96)
	_room("Field").admit(pedestal)
	await _wait(3)
	await _save_shot("pedestal")
	_player().teleport(pedestal.global_position + Vector2(0, 24), 0.0)
	_player().facing = Vector2.UP
	await _wait(5)
	await _hold([&"grab"], 2)
	_expect(_player().health.maximum, health + 1, "health from the pedestal")


# --- Helpers ---


func _world() -> World:
	return current_scene.get_node("World")


func _player() -> Actor:
	return current_scene.player


func _animation() -> String:
	return _player().visual._animation


func _frame() -> int:
	return _player().visual._sprite.frame_coords.x


func _room(room_name: String) -> Room:
	return _world().find(room_name)


func _slime() -> Enemy:
	return _room("Field").get_node("Slime")


func _restart():
	change_scene_to_file(MAIN)
	await _wait(5)


func _walk_out(from: Vector2, action: StringName, room_name: String):
	_player().teleport(from, 0.0) # Also ends any knockback
	while not _player().can_act(): await _wait(1) # An enemy may have pushed her into a pit
	await _hold([action], 20)
	await _wait(40)
	_expect(_world().current_room.name, StringName(room_name), "room after " + action)


func _press_event(event: InputEvent):
	event.pressed = true
	Input.parse_input_event(event)
	await _wait(3)
	var release := event.duplicate()
	release.pressed = false
	Input.parse_input_event(release)
	await _wait(1)


# Leaves the sword in mid-swing
func _swing_at(slime: Enemy):
	slime.global_position = Vector2(440, 660)
	_player().global_position = Vector2(400, 660)
	_player().facing = Vector2.RIGHT
	await _wait(2)
	await _hold([&"attack"], 4)


func _press_key(key: Key):
	var event := InputEventKey.new()
	event.physical_keycode = key
	await _press_event(event)
	await _wait(5)
