extends TestCase

# Checks what every spell does. Each one needs a test named after its file


func test_every_spell_has_a_test():
	var tests: Array = get_script().get_script_method_list().map(func(method: Dictionary) -> String: return method.name)
	for file in ResourceLoader.list_directory(Spellbook.FOLDER):
		_expect("test_" + file.get_basename() in tests, true, file + " has a test")
	for spell in Spellbook.load_all():
		_expect(spell.icon != null and spell.icon.get_size() == Vector2(32, 32), true, spell.resource_path + " has an icon")
		_expect(spell.hit_effect != null, true, spell.resource_path + " has an effect")
		_expect(spell.bolt_effect != null, spell.aim == Spell.Aim.TARGET, spell.resource_path + " has a bolt")
		_expect(spell.title != "" and spell.description != "", true, spell.resource_path + " has a title and description")


# --- Casting ---


func test_spells_cost_mana():
	await _open_space()
	player.spellbook.equip(0, _spell("vanish"))
	var cost := _spell("vanish").cost
	await _hold([&"spell_1"], 20)
	_expect_near(player.mana.current, player.mana.maximum - cost, "mana after a spell", 3.0)
	await _wait(240)
	_expect_near(player.mana.current, player.mana.maximum - cost + 4 * Mana.PER_SECOND, "mana 4 seconds later", 3.0)
	player.mana.spend(player.mana.current)
	player.remove_status(player.statuses()[0])
	await _hold([&"spell_1"], 20)
	_expect(_has(player, "vanish"), false, "casts without mana")
	_add(_object("mana_drop"), player.position.x, player.position.y)
	await _wait(3)
	_expect_near(player.mana.current, 26.0, "mana after a drop", 3.0)
	_add(_object("mana_orb"), player.position.x, player.position.y)
	await _wait(3)
	_expect(player.mana.is_full(), true, "full after an orb")
	var orb := _add(_object("mana_orb"), player.position.x, player.position.y)
	await _wait(3)
	_expect(is_instance_valid(orb), true, "an orb stays while she has all her mana")


func test_the_second_half_of_a_spell_is_free():
	await _open_space()
	var recall := _spell("recall")
	player.cast(recall)
	await _wait(5)
	_expect(recall.cost_now(player.spellbook, player), 0, "cost to return")
	player.cast(_spell("sea_dragon"))
	await _wait(5)
	_expect(_spell("sea_dragon").cost_now(player.spellbook, player), 0, "cost to change back")


func test_buttons_cast_the_ready_spells():
	await _open_space()
	player.spellbook.equip(0, _spell("vanish"))
	player.spellbook.equip(1, _spell("block"))
	await _hold([&"spell_1"], 20)
	_expect(_has(player, "vanish"), true, "the first button casts")
	await _hold([&"spell_2"], 20)
	_expect(_find("ConjuredBlock") != null, true, "the second button casts")


func test_casting_stops_the_player():
	await _open_space()
	player.spellbook.equip(0, _spell("light"))
	Input.action_press(&"move_right")
	await _wait(5)
	Input.action_press(&"spell_1")
	await _wait(3)
	var before := player.global_position
	await _wait(6)
	_expect(player.global_position, before, "position while casting")
	Input.action_release(&"spell_1")
	Input.action_release(&"move_right")
	await _wait(20)


func test_only_some_spells_work_in_the_air():
	await _open_space()
	var slime := _add_calm_slime(160.0)
	player.spellbook.equip(0, _spell("freeze"))
	player.spellbook.equip(1, _spell("vanish"))
	player.teleport(player.global_position, 96.0)
	await _hold([&"spell_1"], 3)
	await _hold([&"spell_2"], 3)
	await _wait(20)
	_expect(_has(slime, "freeze"), false, "a target spell works in the air")
	_expect(_has(player, "vanish"), true, "a self spell works in the air")


func test_one_creation_per_spell():
	await _open_space()
	await _cast("block", 60)
	player.teleport(Vector2(80, 80), 0.0)
	await _cast("block", 60)
	_expect(_count_named("ConjuredBlock"), 1, "blocks after two casts")
	player.teleport(Vector2(80, 240), 0.0)
	await _cast("raise")
	_expect(_count_named("ConjuredBlock") + _count_named("Pillar"), 2, "creations of two spells")


func test_swapping_out_removes_creations():
	await _open_space()
	player.spellbook.equip(0, _spell("block"))
	player.spellbook.equip(1, _spell("raise"))
	await _cast("block", 60)
	player.teleport(Vector2(80, 80), 0.0)
	await _cast("raise", 60)
	player.spellbook.equip(0, _spell("raise"))
	await _wait(60)
	_expect(_count_named("ConjuredBlock") + _count_named("Pillar"), 2, "creations after trading buttons")
	player.spellbook.equip(1, _spell("vanish"))
	await _wait(60)
	_expect(_count_named("ConjuredBlock"), 0, "blocks after swapping it out")
	_expect(_count_named("Pillar"), 1, "pillars after swapping the block out")


# --- Elements ---


func test_flame():
	var slime := await _cast_at_slime("flame")
	await _wait(200)
	_expect(slime.health.current, 1, "health after burning")
	var torch: Trigger = _add(_object("torch"), 160.0)
	await _cast("flame")
	_expect(torch.is_on, true, "the torch is lit")
	torch.queue_free()
	var crate := _add(_object("crate"), 160.0)
	await _cast("flame", 90)
	_expect(is_instance_valid(crate), false, "the crate is left after burning")
	space.set_ground(Vector2i(4, 5), Space.Ground.ICE)
	await _cast("flame")
	_expect(space.ground_at(Vector2i(4, 5)), Space.Ground.WATER, "ice after fire")


func test_freeze():
	var slime := await _cast_at_slime("freeze")
	_expect(slime.is_solid(), true, "a frozen slime is solid")
	slime.push(Vector2.RIGHT * 200)
	await _wait(60)
	_expect(slime.global_position.x > 340.0, true, "it keeps sliding")
	slime.touch(Element.Kind.FIRE)
	_expect(_has(slime, "freeze"), false, "still frozen after fire")


func test_freeze_makes_a_path_over_water():
	await _open_space()
	_fill(Space.Ground.WATER, 3, 0, 4, 10)
	await _cast("freeze")
	_expect(space.ground_at(Vector2i(6, 5)), Space.Ground.ICE, "ground at the far end")
	_expect(space.ground_at(Vector2i(6, 4)), Space.Ground.WATER, "ground beside the path")
	await _hold([&"move_right"], 120)
	_expect(player.health.current, 5, "health after crossing")
	await _wait(8 * 60)
	_expect(space.ground_at(Vector2i(6, 5)), Space.Ground.WATER, "ground after it melts")


func test_wet():
	await _open_space()
	var torch: Trigger = _add(_object("torch"), 120.0)
	var crate := _add(_object("crate"), 80.0, 128.0)
	torch.touch(Element.Kind.FIRE)
	await _cast("wet", 1)
	_expect(torch.is_on, false, "the torch still burns")
	_expect(space.ground_at(Vector2i(3, 5)), Space.Ground.PUDDLE, "ground after soaking it")
	for cell: Vector2i in [Vector2i(1, 5), Vector2i(2, 4), Vector2i(2, 6), Vector2i(3, 4), Vector2i(4, 5)]:
		_expect(space.ground_at(cell), Space.Ground.FLOOR, "ground at %s" % cell)
	_expect(_has(crate, "wet"), false, "wet beside the caster")
	player.facing = Vector2.UP
	await _cast("wet")
	_expect(crate.is_conductive(), true, "a wet crate conducts")
	await _cast("flame", 90)
	_expect(is_instance_valid(crate), true, "a wet crate only dries in fire")
	_expect(_has(crate, "wet"), false, "still wet after fire")
	await _cast("flame", 90)
	_expect(is_instance_valid(crate), false, "a dry crate is left after fire")


func test_parch():
	await _open_space()
	_fill(Space.Ground.WATER, 3, 0, 1, 10)
	var crate := _add(_object("crate"), 80.0, 128.0)
	crate.add_status(_status_of("wet"))
	await _cast("parch", 1)
	_expect(space.ground_at(Vector2i(3, 5)), Space.Ground.FLOOR, "ground after drying")
	_expect(_has(crate, "wet"), false, "the crate is wet")


func test_ground_changes_do_not_get_stuck():
	await _open_space()
	space.set_ground(Vector2i(3, 5), Space.Ground.WATER)
	await _cast("parch", 60)
	await _cast("wet", 60)
	player.facing = Vector2.RIGHT
	await _cast("freeze", 10 * 60)
	_expect(space.ground_at(Vector2i(3, 5)), Space.Ground.WATER, "ground after all changes ended")
	_expect(space.ground_at(Vector2i(4, 5)), Space.Ground.FLOOR, "dry ground after all changes ended")


func test_bolt():
	await _open_space()
	var slime := _add_calm_slime(160.0)
	var iron := _add(_object("iron_crate"), 220.0)
	var machine: Trigger = _add(_object("machine"), 290.0)
	var dry := _add_calm_slime(160.0, 120.0)
	var wet := _add_calm_slime(160.0, 232.0)
	wet.add_status(_status_of("wet"))
	await _cast("bolt")
	_expect(slime.health.current, 2, "health after a shock")
	_expect(iron.has_status((_spell("bolt") as BoltSpell).shock), true, "it jumps to metal")
	_expect(machine.is_on, true, "it powers the machine")
	_expect(dry.health.current, 3, "health of a dry slime nearby")
	_expect(wet.health.current, 2, "health of a wet slime nearby")


# Each spark turns it over, along a line of iron, and any one lever changes the current
func test_latching_machines_and_parity():
	await _open_space()
	var pillar := _add(_object("iron_pillar"), 160.0)
	var machine: Machine = _add(_object("machine"), 240.0)
	machine.latches = true
	var lever: Trigger = _add(_object("switch"), 400.0, 48.0)
	var parity: Parity = _add(_object("parity"), 400.0, 300.0)
	parity.parts = [machine, lever] as Array[Trigger]
	await _cast("bolt", 400)
	_expect(machine.is_on and parity.is_on, true, "on, long after the spark that came through the pillar")
	_expect(machine.to_data(), {"is_on": true}, "it is saved")
	lever.hurt(1)
	await _wait(3)
	_expect(parity.is_on, false, "the current with both on")
	await _cast("bolt")
	_expect(machine.is_on, false, "off after another spark")
	_expect(parity.is_on, true, "the current with one on")
	_expect(is_instance_valid(pillar), true, "the pillar is still there")


# Two machines that only flicker need one spark along a row of iron, also over exactly three tiles
func test_one_spark_for_two_flickering_machines():
	for crates in [1, 2]:
		await _open_space()
		var first: Machine = _add(_object("machine"), 176.0)
		var second: Machine = _add(_object("machine"), 400.0)
		for machine: Machine in [first, second]: machine.seconds = 0.1
		_add(_object("iron_crate"), 272.0)
		if crates == 2: _add(_object("iron_crate"), 336.0)
		player.spellbook.cast(_spell("bolt"), player)
		var were_both_on := false
		for i in 30:
			await _wait(1)
			were_both_on = were_both_on or first.is_on and second.is_on
		_expect(were_both_on, crates == 2, "both on at once with %d crates" % crates)
		_expect(first.is_on or second.is_on, false, "still on half a second later")


func test_a_flickering_torch_stays_lit():
	await _open_space()
	var torch: Torch = _add(_object("torch"), 200.0)
	torch.load_data({"is_on": true})
	torch.flickers = true
	var glows := {}
	for i in 120:
		await _wait(1)
		glows[torch.glow] = true
	_expect([glows.size(), torch.is_on], [2, true], "glows it had, and whether it counts as lit")


func test_bolt_reaches_what_floats_high():
	for spell: String in ["bolt", "flame"]:
		await _open_space()
		var eye: Enemy = _add(load("res://enemies/placeholder_great_eye.tscn"), 220.0)
		eye.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
		await _wait(60)
		await _cast(spell)
		_expect(eye.health.current < eye.health.maximum, spell == "bolt", "the floating eye is reached by " + spell)


func test_gust():
	await _open_space()
	var crate := _add(_object("crate"), 140.0)
	var boulder := _add(_object("boulder"), 180.0, 160.0)
	var before := boulder.global_position
	var slime := _add_calm_slime(190.0)
	var bat: Enemy = _add(BAT, 150.0, 204.0)
	bat.speed = 0.0
	await _wait(20)
	await _cast("gust", 40)
	_expect(bat.global_position.x > 400.0, true, "the bat is blown far away")
	_expect(crate.global_position.x > 148.0, true, "the crate is blown away")
	_expect(boulder.global_position, before, "position of the boulder")
	_expect(slime.global_position.x, 190.0, "x position of a slime, which isn't light")


func test_gust_blows_until_something_is_in_the_way():
	await _open_space()
	_fill(Space.Ground.PIT, 8, 0, 6, 10)
	_fill(Space.Ground.WALL, 25, 0, 1, 10)
	var crate := _add(_object("crate"), 140.0)
	await _cast("gust", 90)
	_expect(is_instance_valid(crate), true, "the crate crosses the pit")
	_expect(crate.global_position.x > 770.0, true, "it goes on to the wall")
	_expect(crate.is_pushed(), false, "it is still moving")
	crate.queue_free()
	_raise(1, 0, 0, 7, 10)
	player.teleport(Vector2(80, 176), 32.0)
	crate = _add(_object("crate"), 140.0)
	await _cast("gust", 120)
	_expect(crate.elevation, 0.0, "height after flying off a ledge")
	_expect(crate.global_position.x > 770.0, true, "it falls only at the wall")


# --- Life ---


func test_grow():
	await _open_space()
	_raise(2, 0, 0, 30, 5)
	player.teleport(Vector2(48, 176), 0.0)
	var seed: Seed = _add(_object("vine_seed"), 80.0)
	await _cast("grow")
	_expect(seed.is_grown, true, "the seed grew")
	player.teleport(Vector2(80, 172), 0.0)
	await _hold([&"move_up"], 90)
	_expect(player.elevation, 64.0, "height after climbing the vine")
	player.teleport(Vector2(48, 176), 0.0)
	player.facing = Vector2.RIGHT
	await _cast("flame")
	_expect(space.can_climb(Vector2i(2, 4)), false, "the vine is left after fire")
	_expect(is_instance_valid(seed) and not seed.is_grown, true, "a burned plant is a seed again")


func test_grow_a_bridge():
	await _open_space()
	_fill(Space.Ground.PIT, 5, 0, 5, 10)
	var seed: Seed = _add_bridge_start(Vector2i.RIGHT, 176.0)
	await _cast("grow")
	_expect(seed.is_grown, true, "the seed grew")
	await _hold([&"move_right"], 120)
	_expect(player.health.current, 5, "health after crossing")
	_expect(player.global_position.x > 320.0, true, "crosses the gap")
	player.facing = Vector2.LEFT
	await _cast("rot", 30)
	_expect(space.bridge_height(Vector2i(7, 5)), -INF, "bridge after rotting")
	_expect(seed.is_grown, false, "the plant is left after rotting")


func _add_bridge_start(way: Vector2i, x: float) -> Seed:
	var start: Seed = _add(_object("bridge_start"), x)
	start.set("way", way)
	return start


func test_seeds_need_a_place_to_grow():
	await _open_space()
	var vine_seed: Seed = _add(_object("vine_seed"), 120.0)
	var span: Seed = _add_bridge_start(Vector2i.RIGHT, 150.0)
	await _cast("grow")
	_expect(vine_seed.is_grown or span.is_grown, false, "a seed grew in the open")
	_expect(vine_seed.can_be_nudged(), true, "it can still be moved")


func test_rot():
	var slime := await _cast_at_slime("rot")
	await _wait(5 * 60)
	_expect(slime.health.current < 3, true, "it loses health")
	var crate := _add(_object("crate"), 160.0)
	await _cast("rot", 90)
	_expect(is_instance_valid(crate), false, "wood is left after rotting")
	var block := _add(_object("block"), 160.0)
	await _cast("rot", 90)
	_expect(is_instance_valid(block), true, "stone withstands it")


# --- Earth ---


func test_quake():
	await _open_space()
	var slime := _add_calm_slime(140.0)
	var bat: Enemy = _add(BAT, 140.0, 120.0)
	var rock := _add(_object("cracked_rock"), 80.0, 112.0)
	space.set_ground(Vector2i(3, 3), Space.Ground.WEAK)
	await _wait(5)
	await _cast("quake", 2)
	_expect(_has(slime, "quake"), true, "the slime fell over")
	_expect(_has(bat, "quake"), false, "the bat fell over")
	_expect(is_instance_valid(rock), false, "the rock is whole")
	_expect(space.ground_at(Vector2i(3, 3)), Space.Ground.PIT, "weak ground after a quake")


func test_raise():
	await _open_space()
	var block := _add(_object("block"), 112.0)
	await _cast("raise", 20)
	_expect(block.elevation > 0.0 and block.elevation < 64.0, true, "it rises slowly")
	await _wait(60)
	_expect(block.elevation, 64.0, "height of a raised block")
	await _hold([&"move_right"], 30)
	_expect(player.elevation, 0.0, "height of the player")
	await _wait(20 * 60)
	_expect(block.elevation, 64.0, "height after a long time")
	await _cast("raise", 90)
	_expect(block.elevation, 0.0, "height after it sinks back")
	_expect(_count_named("Pillar"), 0, "pillars after it sank back")


func test_raise_lifts_what_is_fixed():
	for thing: String in ["hook_post", "switch", "torch", "plaque", "scorch", "machine", "channel", "chest"]:
		await _open_space()
		var body := _add(_object(thing), 112.0)
		await _wait(2)
		await _cast("raise", 70)
		_expect(body.elevation, 64.0, "height of a raised " + thing)
		await _cast("raise", 70)
		_expect([body.elevation, body.is_lifted, _count_named("Pillar")], [0.0, false, 0], "back down, " + thing)


func test_a_raised_switch_works_up_there():
	await _open_space()
	var lever := _add(_object("switch"), 112.0) as Switch
	lever.switch_on()
	await _cast("raise", 70)
	_expect(lever.is_on, true, "it keeps its state")
	_expect(lever.hurtbox.elevation, 64.0, "where it can be hit")
	player.swing_sword()
	await _wait(20)
	_expect(lever.is_on, true, "on, out of the sword's reach")


func test_a_raised_plate_stays_down_under_its_block():
	await _open_space()
	var plate := _add(_object("pressure_plate"), 112.0) as PressurePlate
	var block := _add(_object("block"), 112.0)
	await _wait(3)
	var changes := [0]
	plate.changed.connect(func(_is_on: bool): changes[0] += 1)
	await _cast("raise", 70)
	_expect([plate.is_on, plate.elevation, block.elevation, changes[0]], [true, 64.0, 64.0, 0], "plate and block")
	await _cast("raise", 70)
	_expect([plate.is_on, plate.elevation, block.elevation, changes[0]], [true, 0.0, 0.0, 0], "back down")


func test_a_raised_channel_is_cut_off():
	await _open_space()
	var pieces: Array[ChannelPiece] = []
	for part: Array in [["channel_source", "e", 80.0], ["channel", "ew", 112.0], ["channel_end", "w", 144.0]]:
		var piece := _object(part[0]).instantiate() as ChannelPiece
		piece.sides = part[1]
		if part[0] == "channel_source": piece.source = "water"
		piece.position = Vector2(part[2], 176.0)
		space.admit(piece)
		piece.set_home()
		pieces.append(piece)
	await _wait(4)
	_expect(pieces[2].is_on, true, "water at the end")
	await _cast("raise", 70)
	_expect(pieces[2].is_on, false, "water behind the raised piece")
	await _cast("raise", 70)
	_expect(pieces[2].is_on, true, "water once it is down again")


func test_raise_lifts_what_is_buried():
	await _open_space()
	var block := _add(_object("block"), 112.0)
	await _wait(3)
	block.bury()
	await _cast("raise", 70)
	_expect([block.is_buried, block.elevation], [true, 64.0], "still in the ground, up there")


func test_raise_is_refused():
	for thing: String in ["gate", "gateway", "stairwell", "shop_ware", "counter", "bridge_start", "wall", "bridge", "between"]:
		await _open_space()
		match thing:
			"wall": _fill(Space.Ground.WALL, 3, 5, 1, 1)
			"bridge": space.set_bridge(Vector2i(3, 5), 2)
			"between": _add(_object("switch"), 124.0)
			_: _add(_object(thing), 112.0)
		await _wait(2)
		var before := player.mana.current
		player.cast(_spell("raise"))
		await _wait(5)
		_expect([_count_named("Pillar"), player.mana.current], [0, before], "pillars and mana at " + thing)


func test_raising_another_pillar_lowers_the_first():
	await _open_space()
	await _cast("raise", 60)
	var first := _find("Pillar")
	player.teleport(Vector2(80, 80), 0.0)
	await _cast("raise", 90)
	_expect(is_instance_valid(first), false, "the first pillar is left")
	_expect(_count_named("Pillar"), 1, "pillars after two casts")


func test_raise_leaves_the_caster_down():
	await _open_space()
	player.teleport(Vector2(92, 176), 0.0)
	await _cast("raise", 90)
	_expect(player.elevation, 0.0, "height of the caster")
	_expect(_find("Pillar").global_position.x, 144.0, "x position of the pillar")


func test_seeds_grow_up_a_pillar():
	await _open_space()
	player.teleport(Vector2(144, 240), 0.0)
	player.facing = Vector2.UP
	var seed: Seed = _add(_object("vine_seed"), 144.0, 208.0)
	player.teleport(Vector2(144, 208), 0.0)
	await _cast("raise", 60)
	player.teleport(Vector2(144, 244), 0.0)
	await _cast("grow")
	_expect(_find("Pillar").has_vines, true, "the pillar has vines")
	await _hold([&"move_up"], 50)
	_expect(player.elevation, 64.0, "height after climbing the pillar")
	player.spellbook.clear_creation(_spell("raise"))
	await _wait(60)
	_expect(player.elevation, 0.0, "height after the pillar sank")
	_expect(seed.is_grown, false, "the plant is left without the pillar")


func test_block():
	await _open_space()
	await _cast("block", 1)
	var block := _find("ConjuredBlock")
	_expect(block.elevation, 0.0, "height of the block")
	_expect(block.global_position, Vector2(112, 176), "place of the block")
	await _hold([&"move_right"], 40)
	await _wait(30)
	_expect(block.global_position.x >= 144.0, true, "the block can be pushed")
	await _open_space()
	var slime := _add_calm_slime(112.0)
	await _cast("block", 30)
	_expect(_find("ConjuredBlock"), null, "block where a slime stands")
	_expect(slime.health.current, slime.health.maximum, "health of the slime")


func test_effects_on_the_ground_stay_upright():
	for spell: String in ["erupt", "grow", "wet", "gust"]:
		await _open_space()
		player.facing = Vector2.DOWN
		player.spellbook.cast(load("res://spells/data/%s.tres" % spell), player)
		var effects := space.get_children().filter(func(child: Node) -> bool: return child is Effect)
		_expect(effects.is_empty(), false, spell + " shows no effect")
		_expect(effects.any(func(effect: Effect) -> bool: return effect._sprite.rotation != 0.0), spell == "gust", spell + " turns with the cast")


func test_bury():
	var slime := await _cast_at_slime("bury")
	_expect(slime.is_buried and not slime.can_act(), true, "the slime is under the ground")
	await _wait(5 * 60)
	_expect(slime.is_buried, false, "it stays under the ground")
	var seed: Seed = _add(_object("vine_seed"), 160.0)
	await _cast("bury", 5 * 60)
	_expect(seed.is_buried, true, "the seed stays under the ground")
	var boulder := _add(_object("boulder"), 130.0)
	await _cast("bury")
	_expect(boulder.is_buried, false, "a heavy boulder is under the ground")


func test_buried_seeds_grow():
	await _open_space()
	_raise(2, 0, 0, 30, 5)
	player.teleport(Vector2(48, 176), 0.0)
	var seed: Seed = _add(_object("vine_seed"), 80.0)
	await _cast("bury")
	_expect(seed.is_buried, true, "the seed is buried")
	await _cast("grow")
	_expect(space.can_climb(Vector2i(2, 4)), true, "the vine grew")
	_expect(seed.is_buried, false, "the plant is under the ground")
	await _cast("rot")
	_expect(seed.is_buried, true, "it is a buried seed again")


func test_erupt():
	await _open_space()
	var seed: Seed = _add(_object("vine_seed"), 144.0)
	await _wait(2)
	seed.bury()
	await _cast("erupt", 5)
	_expect(seed.is_buried, false, "the seed is still buried")
	_expect(seed.elevation > 0.0, true, "it is thrown up")
	await _wait(60)
	_expect(seed.elevation, 0.0, "height after it landed")


# --- Force ---


func test_strike():
	var slime := await _cast_at_slime("strike")
	await _wait(30)
	_expect(slime.global_position.x > 260.0, true, "it is pushed away")
	_expect(slime.health.current, 2, "health after a strike")
	slime.queue_free()
	var far := _add_calm_slime(240.0)
	await _cast("strike", 40)
	_expect(far.health.current, 3, "health out of reach")


func test_blast():
	await _open_space()
	var right := _add_calm_slime(128.0)
	var left := _add_calm_slime(40.0)
	await _cast("blast", 2)
	_expect(right.last_motion.x > 0.0 and left.last_motion.x < 0.0, true, "both are pushed away")
	_expect(right.health.current, 2, "health after a blast")


func test_blast_breaks_things():
	await _open_space()
	var spots: Array[Vector2] = [Vector2(130, 176), Vector2(30, 176), Vector2(80, 120), Vector2(80, 232), Vector2(130, 120)]
	var things: Array[Body] = []
	for thing: String in ["iron_crate", "block", "cracked_rock", "crate", "boulder"]:
		var spot: Vector2 = spots[things.size()]
		things.append(_add(_object(thing), spot.x, spot.y))
	var post := _add(_object("hook_post"), 130.0, 232.0)
	space.set_ground(Vector2i(4, 4), Space.Ground.WEAK)
	await _wait(2)
	await _cast("blast", 2)
	_expect(things.filter(is_instance_valid).size(), 0, "breakable things left")
	_expect(is_instance_valid(post), true, "a hook post withstands it")
	_expect(space.ground_at(Vector2i(4, 4)), Space.Ground.PIT, "weak ground after a blast")


func test_lift():
	var slime := await _cast_at_slime("lift")
	await _wait(30)
	_expect(slime.elevation, 32.0, "height of a floating slime")


func test_hook():
	await _open_space()
	_fill(Space.Ground.PIT, 4, 0, 4, 10)
	_add(_object("hook_post"), 300.0)
	await _cast("hook", 60)
	_expect_near(player.global_position.x, 272.0, "x position next to the post", 2.0)
	_expect(player.health.current, 5, "health after crossing")
	var crate := _add(_object("crate"), 400.0, 80.0)
	player.teleport(Vector2(280, 80), 0.0)
	await _cast("hook", 60)
	_expect_near(crate.global_position.x, 308.0, "x position of a hooked crate", 1.5)


func test_magnet():
	await _open_space()
	var iron := _add(_object("iron_crate"), 200.0)
	var block := _add(_object("block"), 200.0, 80.0)
	await _cast("magnet", 40)
	_expect_near(iron.global_position.x, 108.0, "x position of pulled metal", 2.0)
	_expect(block.global_position.x, 200.0, "x position of a stone block")
	var before := iron.global_position.x
	await _cast("magnet", 40)
	_expect(iron.global_position.x > before + 40.0, true, "the next cast pushes it away")


func test_magnet_moves_the_caster():
	await _open_space()
	_add(_object("machine"), 240.0)
	await _cast("magnet", 60)
	_expect_near(player.global_position.x, 212.0, "x position next to the machine", 4.0)
	await _cast("magnet", 60)
	_expect_near(player.global_position.x, 84.0, "x position after being pushed", 4.0)


func test_bind():
	await _open_space()
	_fill(Space.Ground.PIT, 5, 7, 4, 3)
	var block := _add(_object("block"), 144.0)
	await _cast("bind")
	block.teleport(Vector2(144, 240), 0.0)
	await _hold([&"move_right"], 60)
	_expect_near(block.global_position.x - player.global_position.x, 64.0, "distance while walking", 3.0)
	_expect(block.elevation, 0.0, "height over a pit")
	await _hold([&"move_right"], 40)
	await _cast("bind")
	var before := block.global_position
	await _hold([&"move_left"], 30)
	_expect(block.global_position, before, "position after letting go")


func test_walking_toward_what_is_bound():
	await _open_space()
	_fill(Space.Ground.WALL, 9, 0, 1, 10)
	var block := _add(_object("block"), 108.0)
	await _cast("bind")
	var distance := block.global_position.x - player.global_position.x
	await _hold([&"move_right"], 30)
	_expect(player.global_position.x > 110.0, true, "she walks on")
	_expect_near(block.global_position.x - player.global_position.x, distance, "distance while walking toward it", 3.0)
	await _hold([&"move_right"], 120)
	_expect(block.bounds().end.x <= 288.0 and not block.bounds().intersects(player.bounds()), true, "both stop at the wall")
	await _hold([&"move_left"], 20)
	await _cast("bind")
	var before := block.global_position
	await _wait(30)
	_expect(block.global_position, before, "position after letting go")


func test_bound_things_shove_enemies():
	await _open_space()
	_fill(Space.Ground.WALL, 9, 0, 1, 10)
	var block := _add(_object("block"), 144.0)
	await _cast("bind")
	var slime := _add_calm_slime(180.0)
	await _hold([&"move_right"], 30)
	_expect(slime.global_position.x > 190.0, true, "the slime is shoved along")
	_expect(slime.bounds().grow(-0.5).intersects(block.bounds()), false, "the block is inside the slime")
	await _hold([&"move_right"], 60)
	_expect(slime.bounds().end.x <= 288.0 and not slime.bounds().grow(-0.5).intersects(block.bounds()), true, "a slime against a wall stops the block")


func test_what_is_bound_holds_the_caster_back():
	await _open_space()
	_fill(Space.Ground.WALL, 7, 0, 1, 10)
	var block := _add(_object("block"), 260.0)
	player.teleport(Vector2(290, 176), 0.0)
	player.facing = Vector2.LEFT
	await _cast("bind")
	await _hold([&"move_right"], 150)
	_expect(block.is_bound(), true, "still bound at the limit")
	var before := player.global_position.x
	_expect_near(before - block.global_position.x, 160.0, "distance at the limit", 2.0)
	await _hold([&"move_right"], 20)
	_expect_near(player.global_position.x, before, "x position while held back")
	await _hold([&"move_left"], 20)
	_expect(player.global_position.x < before - 10.0, true, "she can walk back")


func test_what_a_bond_lets_go_does_not_snap():
	await _open_space()
	var block := _add(_object("block"), 150.0)
	await _cast("bind")
	block.elevation = 60.0
	var slime := _add_calm_slime(150.0)
	slime.teleport(slime.global_position, 0.0) # Under the block, not on it
	await _cast("bind", 60)
	_expect(block.elevation, 0.0, "height once let go")
	_expect_near(block.global_position.x, 150.0, "x position, not the middle of its tile", 0.5)
	_expect(is_instance_valid(slime), false, "the slime below survives")
	block.teleport(Vector2(150, 176), 60.0)
	await _wait(60)
	_expect_near(block.global_position.x, 144.0, "x position after another fall", 0.5)


func test_bind_lets_go_far_away():
	await _open_space()
	_fill(Space.Ground.WALL, 7, 0, 1, 10)
	var block := _add(_object("block"), 200.0)
	await _cast("bind")
	_expect(block.is_bound(), true, "bound from within four tiles")
	await _hold([&"move_left"], 20)
	_expect(block.is_bound(), true, "bound while it keeps up")
	player.teleport(Vector2(48, 176), 0.0)
	block.teleport(Vector2(205, 176), 0.0)
	await _wait(2)
	_expect(block.is_bound(), true, "bound within five tiles")
	block.teleport(Vector2(212, 176), 0.0)
	await _wait(2)
	_expect(block.is_bound() or _has(block, "bind"), false, "still bound past five tiles")
	player.teleport(Vector2(120, 176), 0.0)
	player.facing = Vector2.RIGHT
	await _cast("bind")
	_expect(block.is_bound(), true, "the next cast binds again")
	player.teleport(Vector2(50, 80), 0.0)
	block.teleport(Vector2(210, 240), 0.0)
	await _wait(2)
	player.teleport(Vector2(80, 80), 0.0)
	player.facing = Vector2.RIGHT
	_add(_object("block"), 200.0, 80.0)
	await _wait(2)
	_expect(block.is_bound(), false, "still bound after getting away again")


func test_bound_things_rise_with_the_caster():
	await _open_space()
	var block := _add(_object("block"), 200.0)
	await _cast("bind")
	player.teleport(player.global_position, 64.0)
	player.is_grounded = false
	await _wait(3)
	_expect(block.elevation > 10.0, true, "it rises too")
	await _wait(60)
	_expect(block.elevation, 0.0, "height once the player is down")


# --- Time and space ---


func test_stop_holds_the_picture():
	await _open_space()
	var animal := _add(_object("grazing_boar"), 160.0)
	var torch := _add(_object("torch"), 160.0, 80.0) as Torch
	torch.touch(Element.Kind.FIRE)
	var slime := _add_calm_slime(240.0)
	await _wait(8)
	slime.hurt(1)
	for body: Body in [animal, torch, slime]: body.add_status((_spell("stop") as StatusSpell).status)
	await _wait(1)
	var look := func(body: Body) -> Array: return [body.visual._animation, body.visual._sprite.frame, body.visual._picture.visible]
	var before := [look.call(animal), look.call(torch), look.call(slime)]
	for i in 60:
		await _wait(1)
		if [look.call(animal), look.call(torch), look.call(slime)] != before: break
	_expect([look.call(animal), look.call(torch), look.call(slime)], before, "pictures while stopped")


func test_mounds_stay_with_their_bodies():
	await _open_space()
	var mounds := Mounds.new(space)
	space.add_child(mounds)
	var blocks := [_add(_object("block"), 160.0), _add(_object("block"), 260.0), _add(_object("block"), 360.0)]
	await _wait(5)
	for block: Body in blocks: block.bury()
	mounds.update()
	var second := mounds._sprites[blocks[1].get_instance_id()]
	var place := second.global_position
	blocks[0].free()
	mounds.update()
	_expect(mounds._sprites.size(), 2, "mounds after one is gone")
	_expect(mounds._sprites[blocks[1].get_instance_id()] == second and second.global_position == place, true, "the second mound stays")


func test_stop():
	var slime := await _cast_at_slime("stop")
	var before := slime.global_position
	for i in 3: slime.push(Vector2.RIGHT * 300)
	await _wait(60)
	_expect(slime.global_position, before, "position while stopped")
	await _wait(200)
	_expect(slime.global_position.x > before.x + 200.0, true, "saved pushes add up")


func test_pushes_by_hand_add_up_while_time_stands_still():
	await _open_space()
	_fill(Space.Ground.PIT, 5, 0, 3, 10)
	var block := _add(_object("block"), 144.0)
	await _cast("stop")
	await _hold([&"move_right"], 115) # Up to it, and five pushes of a third of a second
	_expect(block.global_position.x, 144.0, "place while stopped")
	await _wait(200)
	_expect(block.global_position, Vector2(144.0 + 5 * Space.TILE, 176.0), "place, a tile further for each push and over the pit")
	_expect(block.elevation, 0.0, "height after the flight")


func test_pushes_from_two_sides_add_up():
	await _open_space()
	var block := _add(_object("block"), 144.0)
	await _cast("stop")
	for i in 3: block.save_step(Vector2.RIGHT)
	for i in 2: block.save_step(Vector2.DOWN)
	await _wait(300)
	_expect(block.global_position, Vector2(144.0 + 3 * Space.TILE, 176.0 + 2 * Space.TILE), "place after both")


func test_rewind():
	await _open_space()
	var block := _add(_object("block"), 200.0)
	await _wait(5)
	block.push(Vector2.RIGHT * 400)
	await _wait(40)
	_expect(block.global_position.x > 220.0, true, "the block moved")
	await _wait(3 * 60)
	await _cast("rewind", 30)
	_expect_near(block.global_position.x, 200.0, "x position after rewinding")


func test_swap():
	await _open_space()
	_fill(Space.Ground.PIT, 4, 0, 1, 10)
	var block := _add(_object("block"), 200.0)
	await _cast("swap")
	_expect_near(player.global_position.x, 200.0, "player's x position")
	_expect_near(block.global_position.x, 80.0, "block's x position")


func test_nothing_freezes_in_warm_springs():
	await _open_space()
	_fill(Space.Ground.WATER, 4, 0, 4, 10)
	await _cast("freeze")
	_expect(space.ground_at(Vector2i(4, 5)), Space.Ground.ICE, "cold water after freezing it")
	var tap: Switch = _add(_object("switch"), 400.0)
	var spring: WarmSpring = _object("warm_spring").instantiate()
	spring.position = Vector2(144, 16)
	spring.cells = Vector2i(2, 10)
	spring.triggers.append(tap)
	space.admit(spring)
	await _wait(2)
	_expect(space.ground_at(Vector2i(4, 5)), Space.Ground.ICE, "ice before the spring runs")
	tap.hurt(1)
	await _wait(2)
	_expect([space.ground_at(Vector2i(4, 5)), space.ground_at(Vector2i(6, 5))], [Space.Ground.WATER, Space.Ground.ICE], "ice in the spring, and beside it")
	await _cast("freeze")
	_expect([space.ground_at(Vector2i(4, 5)), space.ground_at(Vector2i(6, 5))], [Space.Ground.WATER, Space.Ground.ICE], "after freezing it again")


func test_spells_pass_bars():
	await _open_space()
	_add(_object("bars"), 144.0)
	var block := _add(_object("block"), 200.0)
	await _hold([&"move_right"], 60)
	_expect(player.global_position.x < 130.0, true, "the bars hold her back")
	await _cast("swap")
	_expect_near(player.global_position.x, 200.0, "player's x position beyond the bars")
	_expect(block.global_position.x < 130.0, true, "the block came out")


func test_buried_things_press_no_plates():
	await _open_space()
	var plate: PressurePlate = _add(_object("pressure_plate"), 144.0)
	var block := _add(_object("block"), 144.0)
	await _wait(5)
	_expect(plate.is_on, true, "the plate below the block")
	await _cast("bury")
	_expect([block.is_buried, plate.is_on], [true, false], "the block is under the ground, and its plate free")
	player.teleport(Vector2(112, 176), 0.0)
	await _cast("erupt", 60)
	_expect([block.is_buried, plate.is_on], [false, true], "thrown up from beside it, it lies on the plate again")


func test_recall():
	await _open_space()
	await _cast("recall", 1)
	player.teleport(Vector2(400, 80), 0.0)
	await _cast("recall", 1)
	_expect(player.global_position, Vector2(80, 176), "position after returning")


func test_retrace():
	await _open_space()
	var asked: Array[Body] = []
	space.way_back_wanted.connect(asked.append)
	await _cast("retrace", 1)
	_expect(asked, [player] as Array[Body], "who wants to go back")


func test_effects_go_away():
	await _open_space()
	_add_calm_slime(200.0)
	for spell in Spellbook.load_all():
		player.spellbook.cast(spell, player)
		await _wait(40)
	player.spellbook.clear_all_creations()
	await _wait(120)
	var left := space.get_children().filter(func(node: Node) -> bool: return node is Effect or node is SpellRing or node is SpellBolt)
	_expect(left.size(), 0, "effects left behind")


func test_statuses_show_effects():
	var slime := await _cast_at_slime("flame")
	_expect(slime.visual._effects.size(), 1, "effects on a burning slime")
	await _wait(200)
	_expect(slime.visual._effects.size(), 0, "effects once the fire is out")


func test_blink():
	await _open_space()
	_fill(Space.Ground.WALL, 3, 0, 2, 10)
	await _cast("blink", 1)
	_expect_near(player.global_position.x, 208.0, "x position past the wall")
	for ground: Space.Ground in [Space.Ground.WATER, Space.Ground.PIT]:
		for start: float in [80.0, 66.0, 94.0]: # Anywhere on the last tile
			await _open_space()
			_fill(ground, 3, 0, 3, 10)
			player.teleport(Vector2(start, 176), 0.0)
			await _cast("blink", 60)
			_expect_near(player.global_position.x, start + 128.0, "x position past three tiles from %d" % start)
			_expect(player.health.current, 5, "health after crossing")


func test_duplicate():
	await _open_space()
	_add(_object("block"), 200.0)
	await _cast("duplicate")
	_expect(_count_named("Block"), 2, "blocks")
	var slime := _add_calm_slime(160.0)
	await _cast("duplicate")
	_expect(is_instance_valid(slime) and _count_type(Enemy) == 1, true, "enemies are not copied")


# --- Mind and senses ---


func test_sea_dragon():
	await _open_space()
	_fill(Space.Ground.WATER, 4, 0, 5, 10)
	await _cast("sea_dragon", 1)
	_expect((player as Player).is_sea_dragon(), true, "she is a dragon")
	await _hold([&"move_right"], 45)
	_expect(player.is_swimming(), true, "she swims")
	_expect(player.visual._animation, "swim", "animation in the water")
	await _hold([&"attack"], 3)
	_expect((player as Player).weapon.is_swinging(), false, "swings while swimming")
	await _cast("sea_dragon", 10)
	_expect((player as Player).is_sea_dragon(), true, "she stays a dragon in the water")
	await _hold([&"move_right"], 60)
	_expect(player.global_position.x > 288.0 and player.health.current == 5, true, "she crosses five tiles of water unharmed")
	_expect(player.visual._sprite.texture.resource_path.contains("player_sea"), true, "she looks like a sea dragon on land too")
	await _cast("sea_dragon", 5)
	_expect((player as Player).is_sea_dragon(), false, "still a dragon after the next cast")
	_expect(player.visual._sprite.texture.resource_path.contains("player_sea"), false, "she still looks like one")
	await _hold([&"move_left"], 60)
	await _wait(60)
	_expect(player.health.current, 4, "health after walking into water as herself")


func test_charm():
	var slime := await _cast_at_slime("charm")
	slime.speed = 120.0
	await _wait(120)
	_expect(player.health.current, 5, "health next to a charmed slime")
	_expect_near(slime.global_position.distance_to(player.global_position), 48.0, "distance it follows at", 6.0)


func test_mind_read():
	await _open_space()
	_add(_object("villager"), 160.0)
	var heard: Array[String] = []
	player.spellbook.thought_heard.connect(func(text: String): heard.append(text))
	await _cast("mind_read")
	_expect(heard.size() == 1 and heard[0].contains("gates"), true, "the villager's thought is heard")


func test_vanish():
	await _open_space()
	var slime: Enemy = _add(SLIME, 160.0)
	_expect(slime.find_target(), player, "target before vanishing")
	await _cast("vanish", 1)
	_expect(slime.find_target(), null, "target after vanishing")


func test_light():
	await _open_space()
	var block := _add(_object("hidden_block"), 160.0)
	await _wait(2)
	_expect(block.is_solid() or block.visible, false, "a hidden block is there")
	await _cast("light", 2)
	_expect(player.light_radius(), 128.0, "pixels of light")
	_expect(block.is_solid() and block.visible, true, "the light shows it")
	player.teleport(Vector2(400, 176), 0.0)
	await _wait(2)
	_expect(block.is_solid(), false, "it stays away from the light")


# --- Helpers ---


func _spell(file: String) -> Spell:
	return load(Spellbook.FOLDER.path_join(file + ".tres"))


func _cast(file: String, ticks := 25):
	player.spellbook.cast(_spell(file), player)
	await _wait(ticks)


func _cast_at_slime(file: String) -> Enemy:
	await _open_space()
	var slime := _add_calm_slime(200.0)
	await _cast(file)
	return slime


func _has(body: Body, file: String) -> bool:
	return body.has_status(_status_of(file))


func _status_of(file: String) -> StatusData:
	return _spell(file).get(&"status")


func _find(node_name: String) -> Body:
	for body in space.bodies:
		if _kind_of(body) == node_name: return body
	return null


func _count_named(node_name: String) -> int:
	return space.bodies.filter(func(body: Body) -> bool: return _kind_of(body) == node_name).size()


func _count_type(type: Variant) -> int:
	return space.bodies.filter(func(body: Body) -> bool: return is_instance_of(body, type)).size()


# Nodes get other names when there are several, so go by their file
func _kind_of(body: Body) -> String:
	return body.scene_file_path.get_file().get_basename().trim_prefix("placeholder_").to_pascal_case()
