extends TestCase

# Checks the rules on heights, water, pits and objects in DESIGN.md


func test_rolling_never_goes_up():
	await _open_space()
	_raise(1, 6, 0, 10, 10)
	await _hold([&"move_right"], 60)
	_expect(player.global_position.x < 184.0, true, "a level blocks walking")
	Input.action_press(&"move_right")
	await _hold([&"roll"], 40)
	Input.action_release(&"move_right")
	_expect(player.elevation, 0.0, "height after rolling at a level")
	_expect(player.global_position.x < 184.0, true, "a level blocks rolling")


func test_roll_distance():
	await _open_space()
	await _hold([&"roll"], 40)
	_expect_near(player.global_position.x, 155.0, "x position after a roll", 0.5)


func test_falling_does_not_hurt():
	await _open_space()
	_raise(3, 0, 0, 4, 10)
	await _wait(2)
	_expect(player.elevation, 96.0, "height on raised ground")
	await _hold([&"move_right"], 60)
	_expect(player.elevation, 0.0, "height after walking off")
	_expect(player.health.current, 5, "health after falling")


func test_stairs():
	await _open_space()
	_raise(1, 0, 0, 30, 4)
	space.set_ground(Vector2i(2, 4), Space.Ground.STAIRS)
	var ticks := 0
	Input.action_press(&"move_up")
	while player.elevation < 32.0 and ticks < 120:
		await _wait(1)
		if player.elevation > 0.0: ticks += 1
	Input.action_release(&"move_up")
	var walking_ticks := 32.0 / player.speed * Engine.physics_ticks_per_second
	_expect_near(ticks, walking_ticks * 2, "ticks to climb a tile, twice those to walk one", 2.0)
	_expect(player.elevation, 32.0, "height after the stairs")
	await _hold([&"move_down"], 60)
	_expect(player.elevation, 0.0, "height after going back down")


func test_bridge_over_and_under():
	await _open_space()
	for level: int in [1, 2]:
		player.teleport(Vector2(80, 176), 0.0)
		for y in 10: space.set_bridge(Vector2i(6, y), level)
		await _hold([&"move_right"], 80)
		_expect(player.global_position.x > 240.0, true, "walks under a bridge at level %d" % level)
		_expect(player.elevation, 0.0, "height after walking under it")
		player.teleport(Vector2(208, 176), level * 32.0)
		await _wait(5)
		_expect(player.elevation, level * 32.0, "stands on the bridge")


func test_bridges_cover_who_is_under_them():
	await _open_space()
	for level: int in [1, 2]:
		space.set_bridge(Vector2i(6, 5), level)
		var bridge := (5 + level) * 32.0 - Space.BRIDGE_SORTING
		for y: float in [162.0, 176.0, 190.0]:
			player.teleport(Vector2(208, y), 0.0)
			await _wait(1)
			_expect(player.visual._sorted.global_position.y < bridge, true, "drawn below a bridge at level %d from y %d" % [level, y])
			player.teleport(Vector2(208, y), level * 32.0)
			await _wait(1)
			_expect(player.visual._sorted.global_position.y > bridge, true, "drawn above a bridge at level %d from y %d" % [level, y])


func test_higher_ground_covers_who_flies_behind_it():
	await _open_space()
	_raise(1, 4, 5, 6, 3)
	for y: float in [130.0, 140.0, 149.0]:
		for elevation: float in [0.0, 8.0, 24.0, 28.0]:
			player.teleport(Vector2(208, y), elevation)
			await _wait(1)
			_expect(player.visual._sorted.global_position.y < Space.ground_sorting(5, 1), true, "drawn below the ground from y %d at height %d" % [y, elevation])
	player.teleport(Vector2(208, 149), 48.0)
	await _wait(1)
	_expect(player.visual._sorted.global_position.y > Space.ground_sorting(5, 1), true, "drawn above ground that is lower")


func test_higher_ground_covers_wings_beside_it():
	await _open_space()
	_raise(1, 6, 3, 2, 5)
	for y in range(100, 252, 4): # All along it, so nothing flickers
		player.teleport(Vector2(180, y), 0.0)
		await _wait(1)
		_expect(_covers(), [-Space.FAR_AWAY, 192.0], "ends of the picture beside a ledge at y %d" % y)
	space.set_bridge(Vector2i(5, 5), 1)
	player.teleport(Vector2(180, 180), 0.0)
	await _wait(1)
	_expect(_covers(), [-Space.FAR_AWAY, 192.0], "ends under a bridge")
	player.teleport(Vector2(268, 180), 0.0)
	await _wait(1)
	_expect(_covers(), [256.0, Space.FAR_AWAY], "ends on the other side")
	player.teleport(Vector2(180, 270), 0.0)
	await _wait(1)
	_expect(_covers(), [-Space.FAR_AWAY, Space.FAR_AWAY], "ends in front of the ledge")
	player.teleport(Vector2(208, 176), 32.0)
	await _wait(1)
	_expect(_covers(), [-Space.FAR_AWAY, Space.FAR_AWAY], "ends on top")


func _covers() -> Array:
	var material: ShaderMaterial = player.visual._sprite.material
	return [material.get_shader_parameter(&"left_end"), material.get_shader_parameter(&"right_end")]


func test_plates_lie_under_who_stands_on_them():
	await _open_space()
	var plate := _add(_object("pressure_plate"), 208.0)
	for y: float in [156.0, 176.0, 196.0]:
		player.teleport(Vector2(208, y), 0.0)
		await _wait(2)
		_expect(plate.visual._sorted.global_position.y < player.visual._sorted.global_position.y, true, "the plate is drawn first from y %d" % y)


func test_things_fit_under_a_bridge():
	await _open_space()
	for y in 10: space.set_bridge(Vector2i(6, y), 1)
	var block := _add(_object("block"), 176.0)
	block.push(Vector2.RIGHT * 500)
	await _wait(60)
	_expect(block.global_position.x > 230.0, true, "a block slides under a bridge")
	player.teleport(Vector2(144, 176), 0.0)
	await _hold([&"roll", &"move_right"], 30)
	_expect(player.global_position.x > 200.0 and player.elevation == 0.0, true, "rolls under a bridge")


func test_water_and_pits_cost_health():
	for ground: Space.Ground in [Space.Ground.WATER, Space.Ground.PIT]:
		await _open_space()
		_fill(ground, 5, 0, 3, 10)
		await _hold([&"move_right"], 40)
		_expect(player.is_sinking(), true, "she sinks first")
		_expect(player.health.current, 5, "health while sinking")
		_expect(player.is_struggling(), ground == Space.Ground.WATER, "she struggles in water only")
		await _wait(90)
		_expect(player.is_sinking(), false, "still sinking later")
		_expect(player.health.current, 4, "health after sinking")
		_expect(player.global_position.x < 160.0, true, "back at the edge")


func test_effects_around_a_body():
	await _open_space()
	Effect.play_around(space, preload("res://assets/art/splash.png"), player.global_position, 0.0, 0.667)
	var heights: Array = space.get_children().filter(func(child: Node) -> bool: return child is Effect).map(func(effect: Effect) -> float: return effect.global_position.y)
	_expect(heights.size(), 2, "parts of the splash")
	_expect(heights[0] < player.global_position.y and heights[1] > player.global_position.y + 1.0, true, "one part is behind her and one in front")


func test_rolls_follow_each_other():
	await _open_space()
	player.facing = Vector2.RIGHT
	await _hold([&"roll"], 5)
	await _hold([&"roll"], 5) # Once more during the first one
	var stood := 0
	for i in 18:
		await _wait(1)
		if not player.is_rolling(): stood += 1
	_expect(stood <= 1, true, "stops between rolls")
	await _wait(20)
	_expect_near(player.global_position.x, 230.0, "x position after two rolls", 2.0)
	await _hold([&"roll"], 1)
	await _wait(1)
	_expect(player.is_rolling(), true, "rolls again")
	await _wait(30)


func test_rolling_over_gaps():
	for ground: Space.Ground in [Space.Ground.WATER, Space.Ground.PIT]:
		for width: int in [2, 3]:
			await _open_space()
			_fill(ground, 6, 0, width, 10)
			player.teleport(Vector2(176, 176), 0.0)
			await _wait(2)
			await _hold([&"roll"], 40)
			await _wait(90)
			_expect(player.health.current, 5 if width == 2 else 4, "health after rolling over %d tiles" % width)
			_expect(player.global_position.x > 256.0, width == 2, "reaches the other side of %d tiles" % width)


func test_rolling_between_ledges():
	for width: int in [2, 3]:
		await _open_space()
		_raise(1, 0, 0, 30, 10)
		_raise(0, 6, 0, width, 10)
		player.teleport(Vector2(192, 176), 32.0)
		await _wait(2)
		Input.action_press(&"move_right")
		await _hold([&"roll"], 30)
		Input.action_release(&"move_right")
		_expect(player.elevation, 32.0 if width == 2 else 0.0, "height after rolling over %d lower tiles" % width)


func test_rolling_dodges():
	await _open_space()
	_add_calm_slime(128.0)
	await _hold([&"roll"], 30)
	_expect(player.health.current, 5, "health after rolling through a slime")


func test_light_things_can_be_carried():
	await _open_space()
	var crate := _add(_object("crate"), 106.0)
	await _hold([&"grab"], 3)
	_expect(crate.is_carried(), true, "the crate is carried")
	_expect(crate.elevation, 38.0, "height of a carried crate")
	await _hold([&"attack"], 3)
	_expect(player.weapon.is_swinging(), false, "swings while carrying")
	await _hold([&"grab"], 5)
	_expect(crate.is_carried(), false, "the crate is still carried")
	_expect_near(crate.global_position.x, 112.0, "x position of the crate put down, in the middle of its tile")
	await _hold([&"grab"], 3)
	Input.action_press(&"move_right")
	await _hold([&"grab"], 60)
	Input.action_release(&"move_right")
	_expect(crate.global_position.x > 200.0 and crate.elevation == 0.0, true, "it was thrown")


func test_dropped_things_crush_and_snap():
	for thing: String in ["crate", "block", "boulder"]:
		await _open_space()
		var slime := _add_calm_slime(208.0)
		var body := _add(_object(thing), 212.0, 180.0, 40.0)
		await _wait(60)
		_expect(is_instance_valid(slime), false, "the slime survives a falling " + thing)
		_expect(body.global_position.distance_to(Vector2(208, 176)) < 0.5, true, "the %s snaps to its tile" % thing)
		_expect(body.elevation, 0.0, "height of the " + thing)


func test_putting_down_off_a_ledge_crushes():
	await _open_space()
	_raise(1, 0, 0, 3, 10)
	player.teleport(Vector2(82, 176), 32.0)
	var slime := _add_calm_slime(112.0)
	var crate := _add(_object("crate"), 60.0)
	player.pick_up(crate)
	player.facing = Vector2.RIGHT
	await _hold([&"grab"], 40)
	_expect(is_instance_valid(slime), false, "the slime below survives")
	_expect(crate.global_position, Vector2(112, 176), "place of the crate")


func test_a_dropped_crate_spares_who_carried_it():
	await _open_space()
	var crate := _add(_object("crate"), 106.0)
	player.pick_up(crate)
	player.throw(Vector2.ZERO, 0.0)
	await _wait(60)
	_expect(player.health.current, 5, "health after dropping it on herself")


func test_attacks_do_not_reach_the_ground_below():
	await _open_space()
	_raise(1, 0, 0, 3, 10)
	player.teleport(Vector2(80, 176), 32.0)
	player.facing = Vector2.RIGHT
	var slime := _add_calm_slime(110.0)
	var bat: Enemy = _add(preload("res://enemies/placeholder_bat.tscn"), 110.0, 190.0)
	bat.speed = 0.0
	await _wait(30)
	await _hold([&"attack"], 30)
	_expect(slime.health.current == slime.health.maximum and bat.health.current == bat.health.maximum, true, "the sword misses both")
	for spell: String in ["blast", "strike", "flame"]:
		player.spellbook.cast(load("res://spells/data/%s.tres" % spell), player)
		await _wait(40)
		_expect(slime.health.current == slime.health.maximum and bat.health.current == bat.health.maximum, true, spell + " misses both")
	_expect(player.health.current, 5, "health next to a bat below")
	player.teleport(Vector2(84, 240), 32.0)
	slime.teleport(Vector2(50, 240), 32.0)
	await _wait(2)
	player.spellbook.cast(load("res://spells/data/blast.tres"), player)
	await _wait(5)
	_expect(slime.health.current < slime.health.maximum, true, "a blast hits at the same height")


func test_cave_ins_yield_from_one_side():
	_open_space()
	var pile: CaveIn = _add(load("res://objects/placeholder_cave_in.tscn"), 176.0)
	pile.safe_side = Vector2.RIGHT
	await _wait(2)
	pile.touch(Element.Kind.QUAKE)
	_expect(pile.is_packed, false, "packed by a quake")
	pile.touch(Element.Kind.BLAST)
	_expect(pile.is_packed, true, "packed by a blast from the wrong side")
	pile.safe_side = Vector2.LEFT
	pile.touch(Element.Kind.BLAST)
	_expect(pile.is_queued_for_deletion(), false, "gone while it is packed")
	pile.appear()
	pile.touch(Element.Kind.BLAST)
	_expect(pile.is_queued_for_deletion(), true, "gone by a blast from the right side, after she was away")


func test_golden_scales():
	await _open_space()
	var lying := _add(_object("golden_scale"), 120.0)
	var buried := _add(_object("golden_scale"), 208.0)
	buried.is_buried = true
	await _hold([&"move_right"], 30)
	_expect(is_instance_valid(lying), false, "the scale is left lying")
	_expect(player.scales, 1, "scales")
	player.teleport(Vector2(208, 176), 0.0)
	await _wait(3)
	_expect(player.scales, 1, "scales while standing on a buried one")
	buried.unearth()
	await _wait(60)
	_expect(player.scales, 2, "scales after it came out")


func test_hearts_heal():
	await _open_space()
	var heart := _add(_object("heart"), 80.0)
	await _wait(3)
	_expect(is_instance_valid(heart), true, "the heart stays while she needs none")
	player.health.damage(2)
	await _wait(3)
	_expect(is_instance_valid(heart), false, "the heart is left lying")
	_expect(player.health.current, 4, "health after a heart")


func test_a_dragon_heart_gives_more_health():
	await _open_space()
	player.health.damage(2)
	var heart := _add(_object("dragon_heart"), 80.0)
	await _wait(3)
	_expect(is_instance_valid(heart), false, "the dragon heart is left lying")
	_expect([player.health.current, player.health.maximum], [6, 6], "health and the most of it")


func test_enemies_drop_things():
	var table: DropTable = load("res://enemies/data/placeholder_drops.tres")
	_expect(table.pick(0.0).resource_path.contains("heart"), true, "a low roll is a heart")
	_expect(table.pick(0.3).resource_path.contains("golden_scale"), true, "a middling roll is a scale")
	_expect(table.pick(0.99), null, "a high roll")
	await _open_space()
	var slime := _add_calm_slime(208.0)
	slime.drops = DropTable.new()
	slime.drops.chances[_object("golden_scale")] = 1.0
	slime.health.damage(99)
	await _wait(60)
	var left := space.bodies.filter(func(body: Body) -> bool: return body is Pickup)
	_expect(left.size(), 1, "things left behind")
	_expect(left[0].elevation, 0.0, "height of what was left")


func test_only_light_things_can_be_carried():
	await _open_space()
	var block := _add(_object("block"), 106.0)
	await _hold([&"grab"], 3)
	_expect(block.is_carried(), false, "a block is carried")


func test_a_hit_drops_what_is_carried():
	await _open_space()
	var crate := _add(_object("crate"), 106.0)
	await _hold([&"grab"], 3)
	_add_calm_slime(88.0)
	await _wait(10)
	_expect(crate.is_carried(), false, "the crate is carried after a hit")


func test_pushing_moves_one_tile():
	await _open_space()
	var block := _add(_object("block"), 112.0)
	await _hold([&"move_right"], 12)
	_expect(block.global_position.x, 112.0, "x position of a block touched briefly")
	await _hold([&"move_right"], 25)
	await _wait(30)
	_expect_near(block.global_position.x, 144.0, "x position of a pushed block")


func test_heavy_things_cannot_be_pushed():
	await _open_space()
	var boulder := _add(_object("boulder"), 112.0)
	await _hold([&"move_right"], 60)
	_expect(boulder.global_position.x, 112.0, "x position of a boulder")


func test_frozen_enemies_slide_when_pushed():
	await _open_space()
	var slime := _add_calm_slime(112.0)
	slime.add_status(load("res://spells/data/freeze.tres").status)
	await _hold([&"move_right"], 60)
	_expect(slime.global_position.x > 180.0, true, "the frozen slime slid away")


func test_enemies_avoid_edges():
	await _open_space()
	_fill(Space.Ground.WATER, 6, 0, 3, 10)
	var slime := _add(SLIME, 336.0)
	player.teleport(Vector2(180, 176), 0.0)
	await _wait(200)
	_expect(is_instance_valid(slime), true, "the slime is alive")


func test_sword_misses_other_levels():
	await _open_space()
	var slime := _add_calm_slime(120.0)
	slime.is_fixed = true
	slime.elevation = 64.0
	await _hold([&"attack"], 20)
	_expect(slime.health.current, 3, "health of a slime two levels up")


func test_returning_to_safe_ground():
	await _open_space()
	for x in range(3, 8): space.set_bridge(Vector2i(x, 5), 1)
	_fill(Space.Ground.PIT, 3, 6, 5, 3)
	player.teleport(Vector2(176, 176), 32.0)
	await _hold([&"move_down"], 40)
	await _wait(60)
	_expect(player.elevation, 32.0, "height after falling off a bridge")
	_expect_near(player.global_position.x, 176.0, "x position after falling off a bridge", 1.0)


func test_ground_from_spells_is_not_safe():
	await _open_space()
	_fill(Space.Ground.WATER, 4, 0, 4, 10)
	for x in range(4, 8): space.change_ground(Vector2i(x, 5), Space.Ground.FLOOR, 1.0)
	await _hold([&"move_right"], 40)
	await _wait(120)
	_expect(player.health.current, 4, "health after the water came back")
	_expect(player.global_position.x < 128.0, true, "back where the ground stays")


func test_heavy_things_fill_water():
	await _open_space()
	_fill(Space.Ground.WATER, 6, 5, 1, 1)
	_add(_object("boulder"), 208.0)
	await _wait(50)
	_expect(space.ground_at(Vector2i(6, 5)), Space.Ground.FLOOR, "ground after a boulder sank")


func test_light_things_float():
	await _open_space()
	_fill(Space.Ground.WATER, 6, 5, 1, 1)
	var crate := _add(_object("crate"), 208.0)
	await _wait(10)
	_expect(is_instance_valid(crate) and crate.is_grounded, true, "the crate floats")


func test_heavy_things_break_weak_floor():
	await _open_space()
	_fill(Space.Ground.WEAK, 6, 5, 1, 1)
	_add(_object("boulder"), 208.0)
	await _wait(3)
	_expect(space.ground_at(Vector2i(6, 5)) != Space.Ground.WEAK, true, "the floor broke")


func test_light_plates_feel_what_lies_still():
	await _open_space()
	var plate := _add(_object("light_plate"), 240.0) as PressurePlate
	var crate := _add(_object("crate"), 144.0)
	var presses := [0]
	plate.changed.connect(func(_is_on: bool): presses[0] += 1)
	crate.push(Vector2(440, 0), Body.Weight.LIGHT, true)
	await _wait(60)
	_expect([presses[0], crate.global_position.x > 300.0], [0, true], "presses by a crate that is blown over it")
	crate.teleport(plate.global_position, 0.0)
	await _wait(3)
	_expect(plate.is_on, true, "a crate that lies on it presses it")


func test_held_zones_are_only_on_while_she_is_there():
	for is_held: bool in [false, true]:
		await _open_space()
		var zone := _add(_object("zone"), 240.0) as Zone
		zone.is_held = is_held
		player.teleport(zone.global_position, 0.0)
		await _wait(3)
		_expect(zone.is_on, true, "on while she is there")
		player.teleport(Vector2(80, 176), 0.0)
		await _wait(3)
		_expect(zone.is_on, not is_held, "on after she left, held: %s" % is_held)


func test_spitters_hit_what_is_ahead():
	for has_block: bool in [false, true]:
		await _open_space()
		var spitter := _add(_object("spitter"), 400.0, 48.0) as Spitter
		var lever := _add(_object("switch"), 80.0, 48.0) as Trigger
		spitter.triggers = [lever]
		player.teleport(Vector2(400, 240), 0.0)
		if has_block: _add(_object("block"), 400.0, 144.0)
		var hits := [0]
		player.hurtbox.hit.connect(func(_attack: AttackData, _away: Vector2, _element: Element.Kind): hits[0] += 1)
		await _wait(200)
		_expect(hits[0], 0, "hits while its lever is off")
		lever.is_on = true
		await _wait(200)
		_expect(hits[0] > 0, not has_block, "hit by it, with a block between them: %s" % has_block)


func test_plate_needs_weight():
	await _open_space()
	var plate: Trigger = _add(_object("pressure_plate"), 208.0)
	var crate := _add(_object("crate"), 208.0)
	await _wait(5)
	_expect(plate.is_on, false, "a light crate presses it")
	crate.queue_free()
	_add(_object("block"), 208.0)
	await _wait(5)
	_expect(plate.is_on, true, "a block presses it")


func test_gate_opens():
	await _open_space()
	var torch: Trigger = _add(_object("torch"), 400.0)
	var gate: Gate = _object("gate").instantiate()
	gate.triggers = [torch]
	gate.position = Vector2(208, 176)
	space.admit(gate)
	_expect(gate.is_solid(), true, "a closed gate blocks")
	torch.touch(Element.Kind.FIRE)
	await _wait(2)
	_expect(gate.is_solid(), false, "an open gate blocks")
	torch.touch(Element.Kind.WATER)
	await _wait(2)
	_expect(gate.is_solid(), true, "a gate closes again")


func test_standing_on_objects():
	await _open_space()
	_add(_object("block"), 208.0)
	player.teleport(Vector2(208, 176), 60.0)
	await _wait(30)
	_expect(player.elevation, 32.0, "height on a block")


func test_winches_share_one_weight():
	await _open_space()
	var low: Switch = _add(load("res://objects/placeholder_switch.tscn"), 208.0)
	var high: Switch = _add(load("res://objects/placeholder_switch.tscn"), 272.0)
	var bell: Switch = _add(load("res://objects/placeholder_switch.tscn"), 336.0)
	for winch: Switch in [low, high]: winch.stays_on = true
	low.turns_off.append(high)
	high.turns_off.append(low)
	bell.turns_on.append(low)
	var picture: Body = _add(load("res://objects/placeholder_weight_top.tscn"), 400.0)
	var deck: Shifter = load("res://objects/placeholder_shifter.tscn").instantiate()
	deck.position = Vector2(496, 176)
	deck.only = "PIT"
	deck.ground = "FLOOR"
	deck.triggers.append(low)
	deck.shows.append(picture)
	space.set_ground(Vector2i(15, 5), Space.Ground.PIT)
	space.admit(deck)
	high.hurt(1)
	await _wait(3)
	_expect([low.is_on, high.is_on], [false, true], "winches after hitting one")
	_expect([space.ground_at(Vector2i(15, 5)), picture.visible], [Space.Ground.PIT, false], "shaft without the weight")
	bell.hurt(1)
	await _wait(3)
	_expect([low.is_on, high.is_on], [true, false], "winches after the bell")
	_expect([space.ground_at(Vector2i(15, 5)), picture.visible], [Space.Ground.FLOOR, true], "shaft with the weight")
	_expect(low.to_data(), {"is_on": true}, "what a changed winch saves")
	high.hurt(1)
	_expect(low.to_data(), {}, "what a winch as at the start saves")
	low.is_on = true
	deck.settle()
	_expect(space.ground_at(Vector2i(15, 5)), Space.Ground.FLOOR, "shaft right after settling")
	low.is_on = false
	deck.appear()
	_expect(space.ground_at(Vector2i(15, 5)), Space.Ground.PIT, "shaft before its room is seen, after a winch elsewhere changed")


func test_loose_sand_follows_its_triggers():
	await _open_space()
	var lever: Trigger = _add(load("res://objects/placeholder_switch.tscn"), 200.0)
	var heaps: Array[LooseSand] = []
	for is_below: bool in [false, true]:
		var heap: LooseSand = load("res://objects/placeholder_loose_sand.tscn").instantiate()
		heap.position = Vector2(80, 80)
		heap.triggers = [lever] as Array[Trigger]
		heap.cells = Vector2i(2, 3)
		heap.while_on = is_below
		space.admit(heap, 0.0)
		heaps.append(heap)
	await _wait(3)
	_expect([heaps[0].amount, heaps[1].amount], [1.0, 0.0], "all of it above")
	lever.is_on = true
	await _wait(30)
	_expect(heaps[0].amount > 0.0 and heaps[0].amount < 1.0, true, "it runs down slowly")
	await _wait(60)
	_expect([heaps[0].amount, heaps[1].amount], [0.0, 1.0], "all of it below")


func test_footprints():
	await _open_space()
	space.free()
	var blueprint := RoomBlueprint.new(Vector2i(30, 10))
	blueprint.fill(Rect2i(0, 0, 30, 10), Space.Ground.FLOOR)
	blueprint.art = load("res://assets/art/winter_tiles.png")
	blueprint.name = "Snow"
	blueprint.prints = &"snow"
	var room := blueprint.to_empty_room()
	root.add_child(room)
	space = room
	player = PLAYER.instantiate()
	player.position = Vector2(80, 176)
	room.admit(player)
	var bat: Enemy = _add(BAT, 400.0, 80.0)
	bat.speed = 0.0
	await _wait(3)
	var prints: Footprints = room._footprints
	_expect(prints.count(), 0, "prints of someone who stands")
	await _hold([&"move_right"], 60)
	_expect(prints.count() > 4, true, "she leaves prints in snow")
	var before := prints.count()
	_expect(prints._leaves_prints(player), true, "she could leave more")
	_expect(prints._leaves_prints(bat), false, "prints of a bat")
	await _save_shot("footprints")
	for x in 30: room.set_ground(Vector2i(x, 5), Space.Ground.ICE)
	await _hold([&"move_left"], 20)
	_expect(prints.count() <= before, true, "more prints on ice")
	await _wait(60 * 15)
	_expect(prints.count(), 0, "prints after a while")
	room.free()
	space = null


func test_a_mana_heart_gives_more_mana():
	await _open_space()
	var before := player.mana.maximum
	player.mana.spend(50)
	_add(_object("mana_heart"), player.position.x + 4.0)
	await _wait(20)
	_expect(player.mana.maximum, before + 20, "most mana")
	_expect(player.mana.current, before + 20, "all of it is there")
	var kept := player.mana.to_data()
	var fresh := Mana.new()
	root.add_child(fresh)
	fresh.load_data(kept)
	_expect([fresh.current, fresh.maximum], [before + 20, before + 20], "after loading")
	fresh.load_data({"current": 30})
	_expect(fresh.current, 30, "from a save without the most")
	fresh.free()


func test_bushes_are_cut_by_the_sword():
	await _open_space()
	var bush: Bush = _add(_object("bush"), 112.0)
	await _wait(3)
	await _hold([&"move_right"], 30)
	_expect(player.global_position.x < 100.0, true, "it stands in the way")
	await _hold([&"attack"], 2)
	await _wait(30)
	_expect(is_instance_valid(bush), false, "still there after a swing")
	_expect(_add(_object("bush"), 300.0).stays_gone(), false, "gone for good")
