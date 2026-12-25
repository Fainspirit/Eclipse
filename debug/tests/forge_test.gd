extends TestCase

# Checks the parts of the Ember Forge: hammers, pans, weights, ingots, fires, and its lord


func test_a_hammer_falls_on_who_steps_below():
	await _open_space()
	var hammer: Hammer = _add(_object("hammer"), 208.0, 176.0) # Columns 5 to 7, rows 4 and 5
	await _wait(40)
	_expect(hammer.is_solid(), false, "a wall while it hangs")
	await _hold([&"move_right"], 60)
	_expect(player.health.current, 4, "health after walking below it")
	_expect(player.global_position.x < 160.0, true, "she is thrown back out")
	await _wait(80)
	player.teleport(Vector2(146, 176), 0.0)
	Input.action_press(&"move_right")
	for i in 3:
		await _hold([&"roll"], 2)
		await _wait(14)
	Input.action_release(&"move_right")
	_expect(player.global_position.x < 160.0, true, "a roll is too slow for it")


func test_a_stopped_hammer_lets_her_and_spells_through():
	await _open_space()
	var hammer: Hammer = _add(_object("hammer"), 208.0, 176.0)
	var crate := _add(_object("crate"), 290.0)
	await _wait(40)
	await _cast("stop", 30)
	_expect(hammer.is_stopped(), true, "stopped")
	await _cast("hook", 60)
	_expect(crate.global_position.x < 130.0, true, "what a hook brings from behind it")
	crate.queue_free()
	await _hold([&"move_right"], 75)
	_expect(player.global_position.x > 256.0, true, "she got to the other side")
	_expect(player.health.current, 5, "health")


func test_something_solid_props_a_hammer_up():
	await _open_space()
	var hammer: Hammer = _add(_object("hammer"), 208.0, 176.0)
	await _wait(40)
	_add(_object("block"), 208.0, 176.0)
	await _wait(40)
	_expect(hammer.is_propped(), true, "propped")
	_expect(hammer.is_on, false, "on, as if it lay on the ground")
	player.teleport(Vector2(100, 144), 0.0)
	await _hold([&"move_right"], 80)
	_expect(player.global_position.x > 200.0, true, "she walks past the block")


func test_a_cold_hammer_is_a_wall_until_its_triggers_are_on():
	await _open_space()
	var switch: Switch = _add(_object("bellows"), 400.0, 80.0)
	var hammer: Hammer = _object("hammer").instantiate()
	hammer.triggers = [switch]
	hammer.position = Vector2(208, 176)
	space.admit(hammer)
	await _wait(60)
	_expect(hammer.is_solid(), true, "a wall")
	_expect(hammer.is_on, true, "on while it lies there")
	switch.hurt(1)
	await _wait(60)
	_expect(hammer.is_solid(), false, "a wall once the bellows work")


func test_a_pan_carries_and_can_be_held():
	await _open_space()
	_fill(Space.Ground.PIT, 4, 0, 12, 10)
	var pan: Ferry = _object("ferry").instantiate()
	pan.track = PackedVector2Array([Vector2(6, 0)])
	pan.position = Vector2(176, 176)
	space.admit(pan)
	player.teleport(Vector2(176, 176), 6.0)
	await _wait(60)
	_expect_near(player.global_position.x, pan.global_position.x, "she goes along", 4.0)
	_expect(pan.global_position.x > 250.0, true, "it travels")
	pan.add_status(_stop())
	var before := pan.global_position
	await _wait(60)
	_expect(pan.global_position, before, "place while stopped")
	await _wait(500)
	_expect(player.health.current, 5, "health after some rides")


func test_a_weight_sinks_unless_it_is_held():
	await _open_space()
	var weight: Counterweight = _add(_object("counterweight"), 112.0)
	player.swing_sword()
	await _wait(20)
	_expect(weight.is_on, true, "on when it was thrown up")
	await _wait(80)
	_expect(weight.is_on, false, "on when it is down")
	player.swing_sword()
	await _wait(20)
	weight.add_status(_stop())
	await _wait(200)
	_expect(weight.is_on, true, "on while its time stands still")
	await _wait(120)
	_expect(weight.is_on, false, "on afterwards")


func test_an_ingot_has_to_cool():
	await _open_space()
	var plate: Trigger = _add(_object("pressure_plate"), 144.0)
	var ingot: Ingot = _add(_object("ingot"), 144.0)
	await _hold([&"move_right"], 90)
	_expect(ingot.global_position.x, 144.0, "place of a hot one she pushes")
	player.teleport(Vector2(80, 176), 0.0)
	await _cast("freeze")
	_expect(ingot.is_hot, false, "hot after the cold")
	_expect(plate.is_on, true, "it holds a plate down although it is frozen")
	await _wait(400)
	await _hold([&"move_right"], 75)
	_expect(ingot.global_position.x > 170.0, true, "a cold one can be pushed")
	ingot.go_home()
	_expect(ingot.is_hot, true, "hot again where it started")


func test_the_ember_lord_has_to_be_put_out():
	await _open_space()
	var lord: EmberLord = _add(load("res://enemies/placeholder_ember_lord.tscn"), 400.0)
	lord.speed = 0.0
	lord.hurtbox.process_mode = Node.PROCESS_MODE_DISABLED
	lord.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
	var full := lord.health.maximum
	lord.touch(Element.Kind.COLD)
	lord.hurt(1)
	_expect(lord.health.current, full, "health while he burns")
	for i in EmberLord.DAMPS - 1: lord.touch(Element.Kind.COLD)
	_expect(lord.is_spent(), true, "out after enough cold")
	lord.touch(Element.Kind.COLD)
	lord.hurt(1)
	_expect(lord.health.current, full - 3, "health once his fire is out")
	lord.start_over()
	lord.is_raining = true
	lord.add_status(_stop())
	_expect(lord.is_spent(), true, "out when he is stopped in his rain")


func test_his_rain_waits_while_he_is_stopped():
	await _open_space()
	var lord: EmberLord = _add(load("res://enemies/placeholder_ember_lord.tscn"), 400.0)
	lord.process_mode = Node.PROCESS_MODE_DISABLED
	lord.add_status(_stop())
	var ember: FallingEmber = load("res://enemies/data/placeholder_falling_ember.tscn").instantiate()
	ember.thrower = lord
	ember.position = Vector2(300, 80)
	space.admit(ember, 100.0)
	await _wait(60)
	_expect(ember.elevation, 100.0, "height while he is stopped")
	ember.thrower = null
	await _wait(60)
	_expect(is_instance_valid(ember), false, "still there after it burst")


func _stop() -> StatusData:
	return load("res://spells/data/stop.tres").status


func _cast(file: String, ticks := 25):
	player.spellbook.cast(load("res://spells/data/%s.tres" % file), player)
	await _wait(ticks)


func test_bellows_keep_going_in_saves():
	await _open_space()
	var pumped: Bellows = _add(_object("bellows"), 300.0)
	_expect(pumped.to_data(), {}, "what is kept of cold ones")
	pumped.hurt(1)
	pumped.hurt(1)
	var loaded: Bellows = _add(_object("bellows"), 400.0)
	loaded.load_data(JSON.parse_string(JSON.stringify(pumped.to_data())))
	await _wait(5)
	_expect(loaded.is_on, true, "on after loading")
