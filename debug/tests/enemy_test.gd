extends TestCase

# Checks how enemies and bosses fight, in an empty space

const FOLDER = "res://enemies"


func test_every_enemy_attacks():
	for file in ResourceLoader.list_directory(FOLDER):
		if file.get_extension() != "tscn": continue
		seed(5)
		await _open_space()
		_player_lives()
		var enemy: Enemy = _add(load(FOLDER.path_join(file)), 200.0)
		_expect(enemy.kind != "" and enemy.thought != "", true, file + " has a kind and a thought")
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
		if file.get_extension() != "tscn": continue
		await _open_space()
		var enemy: Enemy = _add(load(FOLDER.path_join(file)), 200.0)
		await _wait(5)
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
		if file.get_extension() != "tscn" or not FileAccess.get_file_as_string(file).contains("boss.gd"): continue
		var boss: Boss = load(file).instantiate()
		var prize: Pickup = boss.prize.instantiate() if boss.prize else null
		_expect(prize != null and prize.more_health > 0, true, file + " leaves more health")
		if prize: prize.free()
		boss.free()
		found += 1
	_expect(found, 8, "bosses")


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


func _player_lives():
	player.health.maximum = 99
	player.health.current = 99


func _add_still(enemy_name: String, x: float) -> Enemy:
	var enemy: Enemy = _add(load(FOLDER.path_join("placeholder_%s.tscn" % enemy_name)), x)
	enemy.state_machine.process_mode = Node.PROCESS_MODE_DISABLED
	enemy.speed = 0.0
	for child in enemy.state_machine.get_children(): if child is WanderState: child.notice_distance = 0.0
	return enemy
