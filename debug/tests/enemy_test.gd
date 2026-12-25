extends TestCase

# Checks how enemies and bosses fight, in an empty space

const FOLDER = "res://enemies"


func test_every_enemy_attacks():
	for file in ResourceLoader.list_directory(FOLDER):
		if file.get_extension() != "tscn" or file == "placeholder_warden.tscn": continue # It only catches
		seed(5)
		await _open_space()
		_player_lives()
		if file == "placeholder_mire_hand.tscn": _fill(Space.Ground.PUDDLE, 1, 3, 7, 5)
		var enemy: Enemy = _add(load(FOLDER.path_join(file)), 160.0 if file == "placeholder_scarab.tscn" else 200.0)
		_expect(enemy.kind != "" and enemy.thought != "", true, file + " has a kind and a thought")
		if enemy.state_machine.initial is PatrolState and enemy.state_machine.get_child_count() == 1: # It only harms whoever is in its way
			enemy.route = PackedVector2Array([Vector2(-4, 0)])
			enemy.state_machine.initial.enter(enemy)
		var before := player.health.current
		var has_shot := false
		var least := INF
		for i in 900:
			await _wait(1)
			has_shot = has_shot or space.get_children().any(func(child: Node) -> bool: return child is EnemyShot)
			if not is_instance_valid(enemy): break
			least = minf(least, enemy.global_position.distance_to(player.global_position))
			if player.health.current < before: break
		_expect(player.health.current < before, true, "%s hurts her (nearest %.0f, shot %s)" % [file, least, has_shot])
		_expect(is_instance_valid(enemy), true, file + " is still there")


func test_every_enemy_can_be_defeated():
	for file in ResourceLoader.list_directory(FOLDER):
		if file.get_extension() != "tscn" or file == "placeholder_warden.tscn": continue # Can't be
		await _open_space()
		var enemy: Enemy = _add(load(FOLDER.path_join(file)), 200.0)
		await _wait(5)
		if enemy is MagmaCrab: enemy.touch(Element.Kind.WATER)
		if enemy is EmberLord: enemy.spend()
		var fallen := [0]
		enemy.fell.connect(func(_enemy: Enemy): fallen[0] += 1)
		enemy.hurt(99)
		await _wait(5)
		_expect(is_instance_valid(enemy), false, file + " is gone")
		_expect(fallen[0], 1, "times %s fell" % file)


func test_weakness():
	await _open_space()
	var imp := _add_still("ember_imp", 200.0)
	imp.touch(Element.Kind.FIRE)
	_expect(imp.health.current, 3, "its health after fire")
	imp.touch(Element.Kind.WATER)
	_expect(imp.health.current, 1, "its health after water")


func test_the_shield_stops_hits_from_the_front():
	await _open_space()
	var knight := _add_still("knight", 200.0)
	knight.facing = Vector2.LEFT
	var attack: AttackData = load("res://enemies/data/placeholder_light_hit.tres")
	knight._on_hit(attack, Vector2.RIGHT, Element.Kind.NONE)
	_expect(knight.health.current, 5, "health after a hit from the front")
	knight._on_hit(attack, Vector2.LEFT, Element.Kind.NONE)
	_expect(knight.health.current, 4, "health after a hit from behind")
	knight.pose = &"windup"
	knight._on_hit(attack, Vector2.RIGHT, Element.Kind.NONE)
	_expect(knight.health.current, 3, "health after a hit from the front while it attacks")


func test_a_shield_all_round_only_falls_to_a_status():
	await _open_space()
	var king := _add_still("hollow_king", 200.0)
	king.shield_arc = -2.0
	king.guards_attacking = true
	king.facing = Vector2.LEFT
	king.pose = &"windup"
	var attack: AttackData = load("res://enemies/data/placeholder_light_hit.tres")
	king._on_hit(attack, Vector2.LEFT, Element.Kind.NONE)
	_expect(king.health.current, king.health.maximum, "health after a hit from behind while it attacks")
	king.pose = &""
	king.add_status((load("res://spells/data/bolt.tres") as BoltSpell).shock)
	king._on_hit(attack, Vector2.RIGHT, Element.Kind.NONE)
	_expect(king.health.current, king.health.maximum - attack.damage, "health after a hit while it is stunned")


func test_leaping_stays_out_of_water():
	await _open_space()
	_player_lives()
	player.teleport(Vector2(400, 176), 0.0)
	_fill(Space.Ground.WATER, 7, 0, 3, 10)
	var frog: Enemy = _add(load("res://enemies/placeholder_bog_frog.tscn"), 176.0)
	await _wait(400)
	_expect(is_instance_valid(frog) and frog.global_position.x < 224.0, true, "the frog stays on its side")


func test_every_boss_leaves_more_health():
	var found := 0
	for file in _files_in("res://enemies"):
		if file.get_extension() != "tscn" or not file.get_file().begins_with("placeholder_"): continue
		var thing: Node = load(file).instantiate()
		var boss := thing as Boss
		if not boss:
			thing.free()
			continue
		var prize: Pickup = boss.prize.instantiate() if boss.prize else null
		_expect(prize != null and prize.reward.more_health > 0, true, file + " leaves more health")
		if prize: prize.free()
		boss.free()
		found += 1
	_expect(found, 9, "bosses, with the armored one of the Desert Temple")


func test_bosses_stand_firm_and_get_faster():
	await _open_space()
	var boss: Boss = _add_still("slime_king", 300.0)
	var place := boss.global_position
	boss.push(Vector2(900, 0))
	await _wait(20)
	_expect(boss.global_position, place, "its place after a push")
	_expect(boss.haste(), 1.0, "its pauses at first")
	boss.hurt(12)
	_expect(boss.haste() < 0.8, true, "shorter pauses when it is hurt")
	var stop: StatusData = load("res://spells/data/stop.tres").status
	boss.add_status(stop)
	await _wait(100)
	_expect(boss.has_status(stop), false, "still stopped after 1.7 seconds")


func test_the_great_eye_floats_out_of_reach_between_attacks():
	await _open_space()
	var eye := _add_still("great_eye", 300.0)
	await _wait(60)
	var high := eye.elevation
	_expect(high >= Hurtbox.TALLNESS, true, "higher than the sword, at %s" % high)
	_expect(eye.hurtbox.elevation, high, "where it can be hit")
	eye.pose = &"cast"
	await _wait(60)
	_expect(eye.elevation < Hurtbox.TALLNESS and eye.hurtbox.elevation < Hurtbox.TALLNESS, true, "down to attack")
	eye.pose = &""
	await _wait(60)
	eye.add_status(load("res://spells/data/bolt.tres").shock)
	await _wait(45)
	_expect(eye.elevation < Hurtbox.TALLNESS, true, "down when shocked, at %s" % eye.elevation)


func test_erupt_stuns_the_armored_wyrm():
	await _open_space()
	var wyrm := _add_still("armored_wyrm", 250.0)
	await _wait(5)
	var attack: AttackData = load("res://enemies/data/placeholder_light_hit.tres")
	var full := wyrm.health.current
	wyrm._on_hit(attack, Vector2.RIGHT, Element.Kind.NONE)
	_expect(wyrm.health.current, full, "health after a sword hit on its armor")
	wyrm.bury()
	wyrm.dig_up()
	await _wait(3)
	_expect(wyrm.can_act(), false, "acting once it was thrown out")
	wyrm._on_hit(attack, Vector2.RIGHT, Element.Kind.NONE)
	_expect(wyrm.health.current, full - 1, "health after a hit while it lies still")
	await _wait(100)
	_expect(wyrm.can_act(), true, "acting again after a moment")
	wyrm.bury()
	wyrm.unearth()
	_expect(wyrm.can_act(), true, "acting after coming out by itself")


func test_the_frost_heart_puts_lamps_out_and_fire_lights_them():
	await _open_space()
	var heart := _add_still("frost_heart", 220.0)
	var torch: Torch = load("res://objects/placeholder_torch.tscn").instantiate()
	torch.position = heart.position + Vector2(96, 0)
	space.admit(torch)
	heart.touch(Element.Kind.FIRE)
	await _wait(3)
	_expect(torch.is_on, true, "the torch after fire struck the heart")
	heart.burst(Element.Kind.COLD, 480.0)
	_expect(torch.is_on, false, "the torch after the heart let out its cold")

func test_the_thorn_beetle_is_flipped():
	var attack: AttackData = load("res://enemies/data/placeholder_light_hit.tres")
	await _open_space()
	var beetle := _add_still("thorn_beetle", 180.0)
	beetle.facing = Vector2.LEFT
	beetle._on_hit(attack, Vector2.RIGHT, Element.Kind.NONE)
	beetle._on_hit(attack, Vector2.DOWN, Element.Kind.NONE)
	_expect(beetle.health.current, 3, "health after hits from the front and side")
	_expect(beetle.is_pushed(), false, "pushed by the sword")
	beetle._on_hit(attack, Vector2.LEFT, Element.Kind.NONE)
	_expect(beetle.health.current, 2, "health after a hit from behind")
	for spell in ["gust", "strike"]:
		await _open_space()
		_fill(Space.Ground.WALL, 7, 0, 1, 10)
		beetle = _add_still("thorn_beetle", 180.0)
		await _cast(spell, 40)
		_expect(beetle.is_flipped(), true, "flipped against a wall by " + spell)
		var health := beetle.health.current
		beetle._on_hit(attack, Vector2.RIGHT, Element.Kind.NONE)
		_expect(beetle.health.current, health - 1, "health after a hit while flipped")
		await _wait(250)
		_expect(beetle.is_flipped(), false, "still flipped after 4 seconds")
	await _open_space()
	beetle = _add_still("thorn_beetle", 180.0)
	await _cast("strike", 40)
	_expect(beetle.is_flipped(), false, "flipped by a push into nothing")
	beetle.touch(Element.Kind.FIRE)
	_expect(beetle.is_flipped(), true, "flipped by fire")


func test_the_thorn_beetle_turns_slowly():
	await _open_space()
	var beetle: Enemy = _add(load(FOLDER.path_join("placeholder_thorn_beetle.tscn")), 180.0)
	beetle.facing = Vector2.RIGHT
	await _wait(30)
	_expect(beetle.facing, Vector2.RIGHT, "way it faces after half a second")
	await _wait(45)
	_expect(beetle.facing, Vector2.LEFT, "way it faces after 1.25 seconds")


func test_the_sentry_walks_watches_and_is_stunned():
	await _open_space()
	var sentry: Enemy = load(FOLDER.path_join("placeholder_sentry.tscn")).instantiate()
	sentry.route = PackedVector2Array([Vector2(3, 0)])
	sentry.position = Vector2(400, 176)
	space.admit(sentry)
	await _wait(100)
	_expect(sentry.global_position.x > 460.0, true, "it walks its route")
	await _wait(200)
	_expect(sentry.global_position.x < 460.0, true, "and back")
	for facing: Vector2 in [Vector2.RIGHT, Vector2.LEFT]:
		await _open_space()
		sentry = _add(load(FOLDER.path_join("placeholder_sentry.tscn")), 200.0)
		sentry.facing = facing
		await _wait(5)
		_expect(sentry.state_machine.current is ChargeState, facing == Vector2.LEFT, "charges, facing %s" % facing)
	await _cast("bolt", 30)
	var place := sentry.global_position
	await _wait(30)
	_expect(sentry.can_act(), false, "acting after Bolt")
	_expect(sentry.global_position, place, "its place while stunned")
	await _open_space()
	_fill(Space.Ground.WALL, 4, 4, 1, 3)
	sentry = _add(load(FOLDER.path_join("placeholder_sentry.tscn")), 200.0)
	sentry.facing = Vector2.LEFT
	await _wait(5)
	_expect(sentry.state_machine.current is PatrolState, true, "a wall hides her")


func test_charging_into_iron_stuns():
	for is_iron: bool in [true, false]:
		await _open_space()
		_player_lives()
		player.teleport(Vector2(80, 176), 0.0)
		player.hurtbox.process_mode = Node.PROCESS_MODE_DISABLED
		_add(load("res://objects/placeholder_%s.tscn" % ("iron_pillar" if is_iron else "boulder")), 200.0)
		var ram: Enemy = _add(load(FOLDER.path_join("placeholder_storm_ram.tscn")), 290.0)
		var was_stunned := false
		for i in 300:
			await _wait(1)
			was_stunned = was_stunned or not ram.can_act()
		_expect(was_stunned, is_iron, "stunned by charging into %s" % ("an iron pillar" if is_iron else "a boulder"))


func test_scarabs_burst_out_together():
	await _open_space()
	var scarab: Scarab = _add(load(FOLDER.path_join("placeholder_scarab.tscn")), 300.0)
	var other: Scarab = _add(load(FOLDER.path_join("placeholder_scarab.tscn")), 370.0)
	await _wait(20)
	_expect(scarab.is_buried and other.is_buried, true, "buried while she is away")
	player.teleport(Vector2(210, 176), 0.0)
	await _wait(3)
	_expect(scarab.is_buried or other.is_buried, false, "buried once she is near one")
	await _wait(30)
	scarab.touch(Element.Kind.QUAKE)
	other.push(Vector2(100, 0), Body.Weight.LIGHT, true)
	await _wait(3)
	_expect(is_instance_valid(scarab), false, "there after a quake")
	_expect(is_instance_valid(other), false, "there after wind")


func test_the_gargoyle_is_stone_until_she_is_near():
	await _open_space()
	_player_lives()
	var gargoyle: Gargoyle = _add(load(FOLDER.path_join("placeholder_gargoyle.tscn")), 300.0)
	await _wait(10)
	gargoyle.hurt(2)
	_expect(gargoyle.health.current, 4, "health of the statue")
	_expect(gargoyle.hitbox.is_active, false, "the statue hurts")
	player.teleport(Vector2(200, 176), 0.0)
	await _wait(5)
	_expect(gargoyle.is_stone(), false, "stone while she is near")
	gargoyle.hurt(1)
	_expect(gargoyle.health.current, 3, "its health once awake")
	await _open_space()
	gargoyle = _add(load(FOLDER.path_join("placeholder_gargoyle.tscn")), 240.0)
	await _cast("magnet", 30)
	_expect(gargoyle.global_position.x < 150.0, true, "Magnet pulls it, to %.0f" % gargoyle.global_position.x)


func test_the_mire_hand_needs_water_and_breaks_frozen():
	await _open_space()
	_player_lives()
	var hand: Enemy = _add(load(FOLDER.path_join("placeholder_mire_hand.tscn")), 240.0)
	await _wait(200)
	_expect(hand.is_hidden, true, "under, on dry ground")
	_fill(Space.Ground.WATER, 6, 7, 1, 1)
	var has_mud := false
	for i in 400:
		await _wait(1)
		has_mud = has_mud or player.statuses().any(func(status: StatusData) -> bool: return status.title == "Mud")
		if has_mud: break
	_expect(has_mud, true, "its mud slows her")
	var cell := space.cell_at(hand.global_position)
	_expect((cell - Vector2i(6, 7)).length(), 1.0, "tiles from the water")
	hand.add_status(load("res://spells/data/freeze.tres").status)
	hand.hurt(1)
	await _wait(3)
	_expect(is_instance_valid(hand), false, "there after one hit while frozen")


func test_the_frost_shell_mirrors_until_it_cracks():
	var attack: AttackData = load("res://enemies/data/placeholder_light_hit.tres")
	await _open_space()
	_player_lives()
	var shell: FrostShell = _add_still("frost_shell", 180.0)
	shell.facing = Vector2.LEFT
	shell._on_hit(attack, Vector2.RIGHT, Element.Kind.NONE)
	await _cast("strike", 60)
	_expect(shell.health.current, 3, "health after sword and Strike from the front")
	_expect(player.health.current, 98, "her health after Strike comes back")
	shell.touch(Element.Kind.FIRE)
	shell._on_hit(attack, Vector2.RIGHT, Element.Kind.NONE)
	_expect(shell.health.current, 2, "health once cracked")
	_expect(shell.look(), &"cracked", "its look")


func test_the_magma_crab_cools():
	var attack: AttackData = load("res://enemies/data/placeholder_light_hit.tres")
	await _open_space()
	var crab: MagmaCrab = _add_still("magma_crab", 112.0)
	crab._on_hit(attack, Vector2.RIGHT, Element.Kind.NONE)
	crab.hurt(1)
	_expect(crab.health.current, 3, "health while hot")
	await _cast("wet")
	_expect(crab.is_cooled(), true, "cooled by Wet")
	crab.add_status(load("res://spells/data/freeze.tres").status)
	_expect(crab.weight(), Body.Weight.NORMAL, "its weight after Freeze")
	crab.hurt(1)
	_expect(crab.health.current, 2, "health while cool")
	_expect(crab.hitbox.is_active, false, "touching it hurts while cool")
	var place := crab.global_position.x
	await _hold([&"move_right"], 60)
	_expect(crab.global_position.x >= place + Space.TILE - 1.0, true, "she pushes it, from %.0f to %.0f" % [place, crab.global_position.x])
	var plate: Trigger = _add(_object("pressure_plate"), crab.global_position.x)
	await _wait(5)
	_expect(plate.is_on, true, "it holds a plate")
	await _wait(500)
	_expect(crab.is_cooled(), false, "cool after 8 seconds")


func test_the_warden_catches_who_it_sees():
	for place: Array in [[Vector2.LEFT, false, 1], [Vector2.RIGHT, false, 0], [Vector2.LEFT, true, 0]]:
		await _open_space()
		if place[1]: player.add_status(load("res://spells/data/vanish.tres").status)
		var warden: Warden = load(FOLDER.path_join("placeholder_warden.tscn")).instantiate()
		var caught := [0]
		warden.caught.connect(func(_player: Player): caught[0] += 1)
		warden.position = Vector2(200, 176)
		space.admit(warden)
		warden.facing = place[0]
		await _wait(10)
		_expect(caught[0], place[2], "times caught, facing %s, unseen %s" % [place[0], place[1]])
		warden.hurt(99)
		await _wait(3)
		_expect(warden.health.current, 1, "its health")


func test_some_wardens_see_a_light_from_further_away():
	for place: Array in [[0.0, true, 0], [320.0, false, 0], [320.0, true, 1]]:
		await _open_space()
		if place[1]: player.add_status(load("res://spells/data/light.tres").status)
		var warden: Warden = load(FOLDER.path_join("placeholder_warden.tscn")).instantiate()
		var caught := [0]
		warden.caught.connect(func(_player: Player): caught[0] += 1)
		warden.light_distance = place[0]
		warden.position = player.global_position - space.global_position + Vector2(240, 0)
		space.admit(warden)
		warden.facing = Vector2.LEFT
		await _wait(10)
		_expect(caught[0], place[2], "times caught, seeing lights %s pixels far, with a light %s" % [place[0], place[1]])


func test_a_caught_player_is_sent_back():
	if space: space.free()
	space = null
	var main: Node = load("res://main/main.tscn").instantiate()
	root.add_child(main)
	await _wait(5)
	var world: World = main.find_children("*", "World", true, false)[0]
	var entry := world.player.global_position
	var warden: Warden = load(FOLDER.path_join("placeholder_warden.tscn")).instantiate()
	warden.position = entry - world.current_room.global_position + Vector2(64, 0)
	world.current_room.add_child(warden)
	world.current_room.admit(warden)
	warden.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
	await _wait(3)
	world.player.teleport(entry + Vector2(0, 40), world.player.elevation)
	warden.notice(world.player)
	await _wait(3)
	_expect(world.player.global_position, entry, "her place once caught")
	main.free()


func _cast(spell: String, ticks := 25):
	player.spellbook.cast(load("res://spells/data/%s.tres" % spell), player)
	await _wait(ticks)


func _player_lives():
	player.health.maximum = 99
	player.health.current = 99


func _add_still(enemy_name: String, x: float) -> Enemy:
	var enemy: Enemy = _add(load(FOLDER.path_join("placeholder_%s.tscn" % enemy_name)), x)
	enemy.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
	enemy.speed = 0.0
	for child in enemy.state_machine.get_children(): if child is WanderState: child.notice_distance = 0.0
	return enemy


func test_a_weakness_hurts_bosses_only_now_and_then():
	await _open_space()
	var king: Boss = _add_still("slime_king", 300.0)
	var full := king.health.current
	for i in 3: king.touch(Element.Kind.FIRE)
	_expect(king.health.current, full - Enemy.WEAKNESS_DAMAGE, "health after three touches at once")
	await _wait(Boss.WEAKNESS_PAUSE + 1)
	king.touch(Element.Kind.FIRE)
	_expect(king.health.current, full - 2 * Enemy.WEAKNESS_DAMAGE, "health after another one later")
	_fill(Space.Ground.WATER, 10, 2, 8, 7)
	var queen: Boss = _add_still("bog_queen", 440.0)
	queen.is_grounded = true
	await _wait(2)
	var whole := queen.health.current
	if queen.stands_on(Space.Ground.WATER): queen.touch(Element.Kind.FIRE)
	_expect(queen.stands_on(Space.Ground.WATER), true, "the queen is in the water")
	_expect(queen.health.current, whole, "health after fire in the water")
