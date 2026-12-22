extends TestCase

# Checks what every spell does. Each one needs a test named after its file


func test_every_spell_has_a_test():
	var tests: Array = get_script().get_script_method_list().map(func(method: Dictionary) -> String: return method.name)
	for file in ResourceLoader.list_directory(Spellbook.FOLDER):
		_expect("test_" + file.get_basename() in tests, true, file + " has a test")
	for spell in Spellbook.load_all():
		_expect(spell.icon != null and spell.icon.get_size() == Vector2(16, 16), true, spell.resource_path + " has an icon")
		_expect(spell.title != "" and spell.description != "", true, spell.resource_path + " has a title and description")


# --- Casting ---


func test_buttons_cast_the_ready_spells():
	await _open_space()
	player.spellbook.equip(0, _spell("haste"))
	player.spellbook.equip(1, _spell("stone"))
	await _hold([&"spell_1"], 20)
	_expect(_has(player, "haste"), true, "the first button casts")
	await _hold([&"spell_2"], 20)
	_expect(_find("Stone") != null, true, "the second button casts")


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
	var slime := _add_calm_slime(80.0)
	player.spellbook.equip(0, _spell("freeze"))
	player.spellbook.equip(1, _spell("haste"))
	player.jump_with_feather()
	await _hold([&"spell_1"], 3)
	await _hold([&"spell_2"], 3)
	await _wait(20)
	_expect(_has(slime, "freeze"), false, "a target spell works in the air")
	_expect(_has(player, "haste"), true, "a self spell works in the air")


func test_one_creation_per_spell():
	await _open_space()
	await _cast("stone", 60)
	player.teleport(Vector2(40, 40), 0.0)
	await _cast("stone", 60)
	_expect(_count_named("Stone"), 1, "stones after two casts")
	player.teleport(Vector2(40, 120), 0.0)
	await _cast("spring")
	_expect(_count_named("Stone") + _count_named("Spring"), 2, "creations of two spells")


func test_swapping_out_removes_creations():
	await _open_space()
	player.spellbook.equip(0, _spell("stone"))
	player.spellbook.equip(1, _spell("spring"))
	await _cast("stone", 60)
	player.teleport(Vector2(40, 40), 0.0)
	await _cast("spring")
	player.spellbook.equip(0, _spell("spring"))
	await _wait(2)
	_expect(_count_named("Stone") + _count_named("Spring"), 2, "creations after trading buttons")
	player.spellbook.equip(1, _spell("haste"))
	await _wait(2)
	_expect(_count_named("Stone"), 0, "stones after swapping it out")
	_expect(_count_named("Spring"), 1, "springs after swapping stone out")


# --- Statuses on a target ---


func test_freeze():
	var slime := await _cast_at_slime("freeze")
	_expect(slime.is_solid(), true, "a frozen slime is solid")
	slime.push(Vector2.RIGHT * 100)
	await _wait(60)
	_expect(slime.global_position.x > 170.0, true, "it keeps sliding")
	slime.touch(Element.Kind.FIRE)
	_expect(_has(slime, "freeze"), false, "still frozen after fire")


func test_petrify():
	var slime := await _cast_at_slime("petrify")
	_expect(slime.weight(), Body.Weight.HEAVY, "weight of a stone slime")
	slime.hurt(3)
	_expect(slime.health.current, 3, "health of a stone slime")
	await _wait(6 * 60)
	_expect(_has(slime, "petrify"), false, "still stone after a while")


func test_root():
	var slime := await _cast_at_slime("root")
	slime.speed = 60.0
	var before := slime.global_position
	await _wait(30)
	_expect(slime.global_position, before, "position of a rooted slime")


func test_levitate():
	var slime := await _cast_at_slime("levitate")
	await _wait(30)
	_expect(slime.elevation, 16.0, "height of a levitating slime")


func test_bubble():
	await _open_space()
	_fill(Space.Ground.PIT, 8, 0, 6, 10)
	var slime := _add_calm_slime(100.0)
	await _cast("bubble")
	slime.push(Vector2.RIGHT * 60)
	await _wait(60)
	_expect(is_instance_valid(slime) and slime.global_position.x > 150.0, true, "a bubble floats over a pit")


func test_grow():
	await _open_space()
	var crate := _add(_object("crate"), 100.0)
	await _cast("grow")
	_expect(crate.weight(), Body.Weight.HEAVY, "weight of a big crate")
	_expect(crate.tall(), 24.0, "height of a big crate")


func test_shrink():
	await _open_space()
	var boulder := _add(_object("boulder"), 100.0)
	await _cast("shrink")
	_expect(boulder.weight(), Body.Weight.LIGHT, "weight of a small boulder")
	_expect(boulder.tall(), 8.0, "height of a small boulder")


func test_halt():
	var slime := await _cast_at_slime("halt")
	var before := slime.global_position
	for i in 3: slime.push(Vector2.RIGHT * 150)
	await _wait(60)
	_expect(slime.global_position, before, "position while halted")
	await _wait(200)
	_expect(slime.global_position.x > before.x + 100.0, true, "saved pushes add up")


func test_fireball():
	var slime := await _cast_at_slime("fireball")
	await _wait(200)
	_expect(slime.health.current, 1, "health after burning")
	var torch: Trigger = _add(_object("torch"), 80.0)
	await _cast("fireball")
	_expect(torch.is_on, true, "the torch is lit")
	torch.queue_free()
	var crate := _add(_object("crate"), 80.0)
	await _cast("fireball", 90)
	_expect(is_instance_valid(crate), false, "the crate is left after burning")


func test_charm():
	var slime := await _cast_at_slime("charm")
	slime.speed = 60.0
	await _wait(120)
	_expect(player.health.current, 5, "health next to a charmed slime")
	_expect_near(slime.global_position.distance_to(player.global_position), 24.0, "distance it follows at", 3.0)


func test_frighten():
	var slime := await _cast_at_slime("frighten")
	slime.speed = 30.0
	var before := slime.global_position.x
	await _wait(60)
	_expect(slime.global_position.x > before + 20.0, true, "it runs away")


func test_sleep():
	var slime := await _cast_at_slime("sleep")
	slime.speed = 60.0
	var before := slime.global_position
	await _wait(60)
	_expect(slime.global_position, before, "position while asleep")
	slime.hurtbox.hit.emit(load("res://player/data/sword_attack.tres"), Vector2.RIGHT, Element.Kind.NONE)
	_expect(_has(slime, "sleep"), false, "still asleep after a hit")


func test_enrage():
	await _open_space()
	var slime := _add_calm_slime(100.0)
	var other := _add_calm_slime(140.0)
	await _cast("enrage")
	slime.speed = 60.0
	await _wait(60)
	_expect(other.health.current < 3, true, "it hurts the other slime")


func test_expose():
	var slime := await _cast_at_slime("expose")
	slime.hurt(1)
	await _wait(1)
	_expect(is_instance_valid(slime), false, "a slime survives an exposed hit")


func test_burden():
	await _open_space()
	var bat: Enemy = _add(BAT, 100.0)
	bat.speed = 0.0
	await _wait(20)
	_expect(bat.elevation, 9.0, "height of a flying bat")
	await _cast("burden", 60)
	_expect(bat.elevation, 0.0, "height of a heavy bat")


func test_lighten():
	await _open_space()
	var boulder := _add(_object("boulder"), 100.0)
	await _cast("lighten")
	await _cast("shove", 40)
	_expect(boulder.global_position.x > 120.0, true, "a light boulder can be shoved")


func test_rubberize():
	await _open_space()
	var block := _add(_object("block"), 100.0)
	await _cast("rubberize")
	player.teleport(block.global_position, 24.0)
	await _wait(35)
	_expect(player.elevation > 34.0, true, "bounces two levels up")


# --- Statuses on the player ---


func test_haste():
	await _open_space()
	await _cast("haste", 1)
	var before := player.global_position.x
	await _hold([&"move_right"], 30)
	_expect_near(player.global_position.x - before, 64.0, "pixels walked in half a second", 1.5)


func test_vanish():
	await _open_space()
	var slime: Enemy = _add(SLIME, 80.0)
	_expect(slime.find_target(), player, "target before vanishing")
	await _cast("vanish", 1)
	_expect(slime.find_target(), null, "target after vanishing")


func test_feather_fall():
	await _open_space()
	player.teleport(player.global_position, 48.0)
	await _cast("feather_fall", 30)
	_expect(player.elevation > 25.0, true, "still in the air after half a second")


func test_tiny():
	await _open_space()
	for y in 10: space.set_bridge(Vector2i(5, y), 1)
	await _hold([&"move_right"], 60)
	_expect(player.global_position.x < 80.0, true, "too big for a low gap")
	await _cast("tiny", 1)
	await _hold([&"move_right"], 60)
	_expect(player.global_position.x > 96.0, true, "fits when tiny")


func test_tiny_waits_for_room():
	await _open_space()
	for y in 10: space.set_bridge(Vector2i(5, y), 1)
	player.teleport(Vector2(88, 88), 0.0)
	await _cast("tiny", 7 * 60)
	_expect(_has(player, "tiny"), true, "still tiny in a low gap")
	player.teleport(Vector2(200, 88), 0.0)
	await _wait(3)
	_expect(_has(player, "tiny"), false, "still tiny in the open")


func test_giant():
	await _open_space()
	_fill(Space.Ground.WEAK, 6, 0, 1, 10)
	await _cast("giant", 1)
	_expect(player.weight(), Body.Weight.HEAVY, "weight of a giant")
	_expect(player.size_factor(), 1.5, "size of a giant")


func test_flame_sword():
	await _open_space()
	var torch: Trigger = _add(_object("torch"), 60.0)
	await _hold([&"attack"], 20)
	_expect(torch.is_on, false, "a plain sword lights a torch")
	await _cast("flame_sword", 1)
	await _hold([&"attack"], 20)
	_expect(torch.is_on, true, "a burning sword lights a torch")


func test_frost_step():
	await _open_space()
	_fill(Space.Ground.WATER, 5, 0, 6, 10)
	await _cast("frost_step", 1)
	await _hold([&"move_right"], 150)
	_expect(player.health.current, 5, "health after crossing water")
	_expect(player.global_position.x > 176.0, true, "crosses the water")


func test_light():
	await _open_space()
	await _cast("light", 1)
	_expect(player.light_radius(), 64.0, "pixels of light")


# --- Around the player ---


func test_slow_time():
	await _open_space()
	var slime := _add_calm_slime(100.0)
	var crate := _add(_object("crate"), 60.0, 40.0)
	await _cast("slow_time")
	_expect(_has(slime, "slow_time"), true, "the slime is slow")
	_expect(_has(crate, "slow_time"), false, "the crate is slow")


func test_quake():
	await _open_space()
	var slime := _add_calm_slime(70.0)
	var bat: Enemy = _add(BAT, 70.0, 60.0)
	var rock := _add(_object("cracked_rock"), 40.0, 56.0)
	space.set_ground(Vector2i(3, 3), Space.Ground.WEAK)
	await _wait(5)
	await _cast("quake", 2)
	_expect(_has(slime, "quake"), true, "the slime fell over")
	_expect(_has(bat, "quake"), false, "the bat fell over")
	_expect(is_instance_valid(rock), false, "the rock is whole")
	_expect(space.ground_at(Vector2i(3, 3)), Space.Ground.PIT, "weak ground after a quake")


# --- Moving things ---


func test_shove():
	var slime := await _cast_at_slime("shove")
	await _wait(30)
	_expect(slime.global_position.x > 130.0, true, "it is pushed away")


func test_pull():
	var slime := await _cast_at_slime("pull")
	await _wait(30)
	_expect(slime.global_position.x < 70.0, true, "it is pulled closer")


func test_gust():
	await _open_space()
	var crate := _add(_object("crate"), 70.0)
	var boulder := _add(_object("boulder"), 90.0, 80.0)
	var before := boulder.global_position
	await _cast("gust", 40)
	_expect(crate.global_position.x > 74.0, true, "the crate is blown away")
	_expect(boulder.global_position, before, "position of the boulder")


func test_magnet():
	await _open_space()
	var iron := _add(_object("iron_crate"), 100.0)
	var block := _add(_object("block"), 100.0, 40.0)
	await _cast("magnet", 40)
	_expect(iron.global_position.x < 80.0, true, "metal is pulled in")
	_expect(block.global_position.x, 100.0, "x position of a stone block")


func test_repel():
	await _open_space()
	var right := _add_calm_slime(64.0)
	var left := _add_calm_slime(20.0)
	await _cast("repel", 2)
	_expect(right.last_motion.x > 0.0 and left.last_motion.x < 0.0, true, "both are pushed away")


func test_carry():
	await _open_space()
	var block := _add(_object("block"), 60.0)
	await _cast("carry")
	_expect(block.is_carried(), true, "the block is carried")
	_expect(block.elevation, 14.0, "height of a carried block")
	await _cast("carry", 60)
	_expect(block.is_carried(), false, "the block is still carried")
	_expect(block.global_position.x > 80.0 and block.elevation == 0.0, true, "it was thrown")


func test_swap():
	await _open_space()
	_fill(Space.Ground.PIT, 4, 0, 1, 10)
	var block := _add(_object("block"), 100.0)
	await _cast("swap")
	_expect_near(player.global_position.x, 100.0, "player's x position")
	_expect_near(block.global_position.x, 40.0, "block's x position")


func test_hook():
	await _open_space()
	_fill(Space.Ground.PIT, 4, 0, 4, 10)
	_add(_object("hook_post"), 150.0)
	await _cast("hook", 60)
	_expect_near(player.global_position.x, 136.0, "x position next to the post", 1.0)
	_expect(player.health.current, 5, "health after crossing")
	var crate := _add(_object("crate"), 200.0, 40.0)
	player.teleport(Vector2(140, 40), 0.0)
	await _cast("hook", 60)
	_expect_near(crate.global_position.x, 154.0, "x position of a hooked crate", 1.5)


func test_tie():
	await _open_space()
	var first := _add(_object("block"), 100.0)
	await _cast("tie")
	first.teleport(Vector2(200, 40), 0.0)
	var second := _add(_object("block"), 100.0)
	await _cast("tie")
	await _wait(5)
	_expect(first.global_position.distance_to(second.global_position) < 40.0, true, "they are drawn together")
	await _cast("tie", 1)
	player.spellbook.clear_all_creations()
	_expect(first.tied_to, null, "still tied after untying")


func test_rewind():
	await _open_space()
	var block := _add(_object("block"), 100.0)
	await _wait(5)
	block.push(Vector2.RIGHT * 200)
	await _wait(40)
	_expect(block.global_position.x > 110.0, true, "the block moved")
	await _cast("rewind", 30)
	_expect_near(block.global_position.x, 100.0, "x position after rewinding")


func test_undo():
	await _open_space()
	await _hold([&"move_right"], 60)
	await _cast("undo", 1)
	_expect_near(player.global_position.x, 40.0, "x position after undoing", 0.5)


func test_duplicate():
	await _open_space()
	_add(_object("block"), 100.0)
	await _cast("duplicate")
	_expect(_count_named("Block"), 2, "blocks")
	var slime := _add_calm_slime(80.0)
	await _cast("duplicate")
	_expect(is_instance_valid(slime) and _count_type(Enemy) == 1, true, "enemies are not copied")


# --- Ground ---


func test_ice_path():
	await _open_space()
	_fill(Space.Ground.WATER, 3, 0, 4, 10)
	await _cast("ice_path", 1)
	_expect(space.ground_at(Vector2i(6, 5)), Space.Ground.ICE, "ground at the far end")
	_expect(space.ground_at(Vector2i(6, 4)), Space.Ground.WATER, "ground beside the path")
	await _hold([&"move_right"], 120)
	_expect(player.health.current, 5, "health after crossing")
	await _wait(8 * 60)
	_expect(space.ground_at(Vector2i(6, 5)), Space.Ground.WATER, "ground after it melts")


func test_dry():
	await _open_space()
	_fill(Space.Ground.WATER, 3, 0, 1, 10)
	await _cast("dry", 1)
	_expect(space.ground_at(Vector2i(3, 5)), Space.Ground.FLOOR, "ground after drying")


func test_rain():
	await _open_space()
	var torch: Trigger = _add(_object("torch"), 60.0)
	torch.touch(Element.Kind.FIRE)
	await _cast("rain", 1)
	_expect(torch.is_on, false, "the torch still burns")
	_expect(space.ground_at(Vector2i(3, 5)), Space.Ground.PUDDLE, "ground after rain")


func test_hole():
	await _open_space()
	var slime := _add_calm_slime(56.0)
	await _cast("hole", 5)
	_expect(is_instance_valid(slime), false, "the slime is still there")
	await _wait(4 * 60)
	_expect(space.ground_at(Vector2i(3, 5)), Space.Ground.FLOOR, "ground after it closes")


func test_raise():
	await _open_space()
	var block := _add(_object("block"), 56.0)
	await _cast("raise", 2)
	_expect(block.elevation, 16.0, "height of a raised block")
	await _wait(8 * 60 + 60)
	_expect(block.elevation, 0.0, "height after it sinks back")


func test_sink():
	await _open_space()
	_raise(1, 3, 5, 1, 1)
	await _cast("sink", 1)
	_expect(space.level_at(Vector2i(3, 5)), 0, "level after sinking")


func test_vine_bridge():
	await _open_space()
	_fill(Space.Ground.PIT, 3, 0, 5, 10)
	await _cast("vine_bridge", 1)
	await _hold([&"move_right"], 80)
	_expect(player.health.current, 5, "health after crossing")
	_expect(player.global_position.x > 128.0, true, "crosses the gap")
	player.facing = Vector2.LEFT
	await _cast("fireball", 30)
	_expect(space.bridge_height(Vector2i(6, 5)), -INF, "bridge after fire")


func test_vine_ladder():
	await _open_space()
	_raise(3, 3, 0, 10, 10)
	await _cast("vine_ladder", 1)
	await _hold([&"move_right"], 90)
	_expect(player.elevation, 48.0, "height after climbing three levels")


# --- Creations ---


func test_stone():
	await _open_space()
	var slime := _add_calm_slime(56.0)
	await _cast("stone", 60)
	_expect(slime.health.current, 1, "health after a stone lands on it")
	_expect(_find("Stone").elevation, 0.0, "height of the stone")


func test_ice_pillar():
	await _open_space()
	await _cast("ice_pillar", 1)
	_expect(_count_named("IcePillar"), 0, "pillars on dry ground")
	space.set_ground(Vector2i(3, 5), Space.Ground.WATER)
	await _cast("ice_pillar", 1)
	_expect(_find("IcePillar").is_solid(), true, "the pillar is solid")
	_find("IcePillar").touch(Element.Kind.FIRE)
	await _wait(70)
	_expect(_count_named("IcePillar"), 0, "pillars after fire")


func test_spring():
	await _open_space()
	await _cast("spring", 1)
	player.teleport(_find("Spring").global_position, 20.0)
	await _wait(35)
	_expect(player.elevation > 30.0, true, "bounces up")


func test_spark_orb():
	await _open_space()
	var machine: Trigger = _add(_object("machine"), 80.0)
	await _cast("spark_orb", 5)
	_expect(machine.is_on, true, "the machine runs")


func test_barrier():
	await _open_space()
	await _cast("barrier", 1)
	_expect(_count_starting_with("Barrier"), 3, "pieces of the barrier")
	await _hold([&"move_right"], 60)
	_expect(player.global_position.x < 48.0, true, "it blocks the way")


func test_decoy():
	await _open_space()
	var slime := _add_calm_slime(90.0)
	await _cast("decoy", 1)
	player.teleport(Vector2(300, 88), 0.0)
	_expect(slime.find_target() is Player, false, "the slime goes for the player")


func test_updraft():
	await _open_space()
	await _cast("updraft", 50)
	_expect(player.elevation > 30.0, true, "it lifts the player")


# --- Moving the player ---


func test_dash():
	await _open_space()
	await _cast("dash", 30)
	_expect(player.global_position.x > 90.0, true, "it moves the player ahead")


func test_blink():
	await _open_space()
	_fill(Space.Ground.WALL, 3, 0, 2, 10)
	await _cast("blink", 1)
	_expect_near(player.global_position.x, 88.0, "x position past the wall")


func test_recall():
	await _open_space()
	await _cast("recall", 1)
	player.teleport(Vector2(200, 40), 0.0)
	await _cast("recall", 1)
	_expect(player.global_position, Vector2(40, 88), "position after returning")


# --- Others ---


func test_spark():
	await _open_space()
	var slime := _add_calm_slime(80.0)
	var iron := _add(_object("iron_crate"), 110.0)
	var machine: Trigger = _add(_object("machine"), 145.0)
	var dry := _add_calm_slime(80.0, 60.0)
	await _cast("spark")
	_expect(slime.health.current, 2, "health after a shock")
	_expect(_has_status_titled(iron, "Spark"), true, "it jumps to metal")
	_expect(machine.is_on, true, "it powers the machine")
	_expect(dry.health.current, 3, "health of a dry slime nearby")


func test_reveal():
	await _open_space()
	var block := _add(_object("hidden_block"), 100.0)
	_expect(block.is_solid(), false, "a hidden block is solid")
	await _cast("reveal", 2)
	_expect(block.is_solid() and block.visible, true, "a revealed block is solid")


func test_mind_read():
	await _open_space()
	_add(_object("villager"), 80.0)
	var heard: Array[String] = []
	player.spellbook.thought_heard.connect(func(text: String): heard.append(text))
	await _cast("mind_read")
	_expect(heard.size() == 1 and heard[0].contains("gates"), true, "the villager's thought is heard")


# --- Helpers ---


func _spell(file: String) -> Spell:
	return load(Spellbook.FOLDER.path_join(file + ".tres"))


func _cast(file: String, ticks := 25):
	player.spellbook.cast(_spell(file), player)
	await _wait(ticks)


func _cast_at_slime(file: String) -> Enemy:
	await _open_space()
	var slime := _add_calm_slime(100.0)
	await _cast(file)
	return slime


func _has(body: Body, file: String) -> bool:
	return body.has_status((_spell(file) as StatusSpell).status)


func _has_status_titled(body: Body, title: String) -> bool:
	return body.has_status((_spell(title.to_lower()) as SparkSpell).shock)


func _find(node_name: String) -> Body:
	for body in space.bodies:
		if _kind_of(body) == node_name: return body
	return null


func _count_named(node_name: String) -> int:
	return space.bodies.filter(func(body: Body) -> bool: return _kind_of(body) == node_name).size()


func _count_starting_with(text: String) -> int:
	return space.bodies.filter(func(body: Body) -> bool: return _kind_of(body).begins_with(text)).size()


func _count_type(type: Variant) -> int:
	return space.bodies.filter(func(body: Body) -> bool: return is_instance_of(body, type)).size()


# Nodes get other names when there are several, so go by their file
func _kind_of(body: Body) -> String:
	return body.scene_file_path.get_file().get_basename().trim_prefix("placeholder_").to_pascal_case()
