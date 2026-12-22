extends TestCase

# Checks the rules on heights, water, pits and objects in DESIGN.md


func test_jumping_onto_a_level():
	await _open_space()
	_raise(1, 6, 0, 10, 10)
	await _hold([&"move_right"], 60)
	_expect(player.global_position.x < 92.0, true, "a level blocks walking")
	Input.action_press(&"move_right")
	await _hold([&"jump"], 40)
	Input.action_release(&"move_right")
	_expect(player.elevation, 16.0, "height after jumping up")


func test_two_levels_are_too_high():
	await _open_space()
	_raise(2, 6, 0, 10, 10)
	await _hold([&"move_right"], 40)
	Input.action_press(&"move_right")
	await _hold([&"jump"], 40)
	Input.action_release(&"move_right")
	_expect(player.elevation, 0.0, "height after jumping at two levels")


func test_no_jumping_without_the_feather():
	await _open_space()
	player.has_feather = false
	await _hold([&"jump"], 5)
	_expect(player.elevation, 0.0, "height without the feather")


func test_falling_does_not_hurt():
	await _open_space()
	_raise(3, 0, 0, 4, 10)
	await _wait(2)
	_expect(player.elevation, 48.0, "height on raised ground")
	await _hold([&"move_right"], 60)
	_expect(player.elevation, 0.0, "height after walking off")
	_expect(player.health.current, 5, "health after falling")


func test_stairs():
	await _open_space()
	_raise(1, 0, 0, 30, 4)
	space.set_ground(Vector2i(2, 4), Space.Ground.STAIRS)
	await _hold([&"move_up"], 40)
	_expect(player.elevation, 16.0, "height after the stairs")
	await _hold([&"move_down"], 40)
	_expect(player.elevation, 0.0, "height after going back down")


func test_bridge_over_and_under():
	await _open_space()
	for y in 10: space.set_bridge(Vector2i(6, y), 2)
	await _hold([&"move_right"], 80)
	_expect(player.global_position.x > 120.0, true, "walks under a bridge")
	player.teleport(Vector2(104, 88), 32.0)
	await _wait(5)
	_expect(player.elevation, 32.0, "stands on the bridge")


func test_water_and_pits_cost_health():
	for ground: Space.Ground in [Space.Ground.WATER, Space.Ground.PIT]:
		await _open_space()
		_fill(ground, 5, 0, 3, 10)
		await _hold([&"move_right"], 40)
		await _wait(5)
		_expect(player.health.current, 4, "health after sinking")
		_expect(player.global_position.x < 80.0, true, "back at the edge")


func test_jumping_over_a_gap():
	await _open_space()
	_fill(Space.Ground.PIT, 6, 0, 2, 10)
	Input.action_press(&"move_right")
	await _wait(38)
	await _hold([&"jump"], 40)
	Input.action_release(&"move_right")
	_expect(player.health.current, 5, "health after a jump")
	_expect(player.global_position.x > 128.0, true, "reaches the other side")


func test_enemies_avoid_edges():
	await _open_space()
	_fill(Space.Ground.WATER, 6, 0, 3, 10)
	var slime := _add(SLIME, 168.0)
	player.teleport(Vector2(90, 88), 0.0)
	await _wait(200)
	_expect(is_instance_valid(slime), true, "the slime is alive")


func test_sword_misses_other_levels():
	await _open_space()
	var slime := _add_calm_slime(60.0)
	slime.is_fixed = true
	slime.elevation = 32.0
	await _hold([&"attack"], 20)
	_expect(slime.health.current, 3, "health of a slime two levels up")


func test_heavy_things_fill_water():
	await _open_space()
	_fill(Space.Ground.WATER, 6, 5, 1, 1)
	_add(_object("boulder"), 104.0)
	await _wait(10)
	_expect(space.ground_at(Vector2i(6, 5)), Space.Ground.FLOOR, "ground after a boulder sank")


func test_light_things_float():
	await _open_space()
	_fill(Space.Ground.WATER, 6, 5, 1, 1)
	var crate := _add(_object("crate"), 104.0)
	await _wait(10)
	_expect(is_instance_valid(crate) and crate.is_grounded, true, "the crate floats")


func test_heavy_things_break_weak_floor():
	await _open_space()
	_fill(Space.Ground.WEAK, 6, 5, 1, 1)
	_add(_object("boulder"), 104.0)
	await _wait(3)
	_expect(space.ground_at(Vector2i(6, 5)) != Space.Ground.WEAK, true, "the floor broke")


func test_plate_needs_weight():
	await _open_space()
	var plate: Trigger = _add(_object("pressure_plate"), 104.0)
	var crate := _add(_object("crate"), 104.0)
	await _wait(5)
	_expect(plate.is_on, false, "a light crate presses it")
	crate.queue_free()
	_add(_object("block"), 104.0)
	await _wait(5)
	_expect(plate.is_on, true, "a block presses it")


func test_gate_opens():
	await _open_space()
	var torch: Trigger = _add(_object("torch"), 200.0)
	var gate: Gate = _object("gate").instantiate()
	gate.triggers = [torch]
	gate.position = Vector2(104, 88)
	space.admit(gate)
	_expect(gate.is_solid(), true, "a closed gate blocks")
	torch.touch(Element.Kind.FIRE)
	_expect(gate.is_solid(), false, "an open gate blocks")
	torch.touch(Element.Kind.WATER)
	_expect(gate.is_solid(), true, "a gate closes again")


func test_standing_on_objects():
	await _open_space()
	_add(_object("block"), 104.0)
	player.teleport(Vector2(104, 88), 30.0)
	await _wait(30)
	_expect(player.elevation, 16.0, "height on a block")
