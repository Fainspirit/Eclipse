extends TestCase

# Fights the Bog Queen in her room of the Swamp Ruins with nothing but the buttons a player has: moving, the sword,
# Freeze and Flame, with her health and her mana. The plan: freeze the pool the Queen is about to jump to, walk out on
# the ice when she lands on it and cut her. --log after `--` tells how it went

const MAIN = "res://main/main.tscn"
const SPELLS = "res://spells/data/%s.tres"
const FIGHT_SECONDS = 150
const LANES: Array[int] = [9, 16] # Columns of the floor beside the pools, west and east of the middle

var world: World
var queen: Boss
var _is_logging := false
var _slips := 0
var _was_slipped := false
var _last_health := 0


func _initialize() -> void:
	_is_logging = "--log" in OS.get_cmdline_user_args()
	super()


func test_the_bog_queen_can_be_beaten_by_playing():
	for attempt in 3:
		seed(11 + attempt)
		await _start()
		await _fight()
		var fallen := not is_instance_valid(queen) or queen.health.is_empty()
		if _is_logging: print("seed %d: she %s, %d health left, the Queen slipped %d times" % [11 + attempt, "won" if fallen else "lost", player.health.current, _slips])
		_expect(fallen, true, "the Queen is beaten, seed %d" % (11 + attempt))
		_expect(player.health.current > 0, true, "she lives, seed %d" % (11 + attempt))
		_expect(_slips > 0, true, "the Queen slipped on a frozen pool, seed %d" % (11 + attempt))


func _start():
	change_scene_to_file(MAIN)
	for i in 2: await process_frame
	await _wait(5)
	world = current_scene.world
	player = current_scene.player
	var builder := MapBuilder.new()
	builder.build_dungeon(MapBuilder.read_dungeon(MapBuilder.MAPS + "/old_kingdom/06_swamp_ruins.json"))
	var rooms: Array[Room] = []
	for blueprint in builder.rooms: rooms.append(blueprint.to_room())
	world.use_rooms(rooms, builder.start)
	var room: Room = world.get_node(^"QueenPools")
	world._put_player(Vector3(room.position.x + 12.5 * Space.TILE, room.position.y + 15.5 * Space.TILE, 0.0))
	player.spellbook.forget_all()
	for spell in ["freeze", "flame"]: player.spellbook.learn(load(SPELLS % spell))
	await _wait(5)
	_slips = 0
	queen = null
	for body in room.get_children(): if body is Boss: queen = body


func _fight():
	for tick in FIGHT_SECONDS * 60:
		await physics_frame
		_release() # What was pressed last tick has been read
		if not is_instance_valid(queen) or queen.health.is_empty() or player.is_dead(): break
		var is_slipped := queen.has_status(queen.slip_status)
		if is_slipped and not _was_slipped: _slips += 1
		_was_slipped = is_slipped
		if _is_logging and tick % 300 == 0: print("  %ds: her %d, mana %d, Queen %d" % [tick / 60, player.health.current, player.mana.current, queen.health.current])
		var room := queen.space
		var her_cell := room.cell_at(player.global_position)
		if _is_logging and player.health.current < _last_health:
			var shots := room.get_children().filter(func(child: Node) -> bool: return child is EnemyShot).size()
			print("  hurt at %.1fs, %.0f from her, %d shots about, state %s, slipped %s, at %s on %s, her %s, queen at %s" % [tick / 60.0, player.global_position.distance_to(queen.global_position), shots, queen.state_machine.current.name, is_slipped, her_cell_of(), room.ground_at(her_cell_of()), player.is_sinking(), room.cell_at(queen.global_position)])
		_last_health = player.health.current
		if _dodge(room): continue
		if not queen.can_act(): # Lying open
			_strike(her_cell, room.cell_at(queen.global_position), tick)
			continue
		var state := queen.state_machine.current
		var goal: Vector2 = state._goal if state is PoolLeapState else Vector2.INF
		if goal == Vector2.INF: goal = _next_pool()
		var pool := room.cell_at(goal)
		var lane := Vector2i(LANES[0] if pool.x < 13 else LANES[1], pool.y)
		var toward := Vector2i(signi(pool.x - lane.x), 0)
		var away := player.global_position.distance_to(queen.global_position)
		if away < 90.0 and not queen.is_grounded: _walk_from(queen.global_position) # Out from under her
		elif room.ground_at(pool) == Space.Ground.ICE: _go_to(her_cell, Vector2i(lane.x, lane.y + (2 if lane.y < 9 else -2))) # Wait beside it
		elif her_cell != lane or absf(player.global_position.y - room.center_of(lane).y) > 6.0: _go_to(her_cell, lane)
		elif player.facing != Vector2(toward): _press(toward)
		elif player.mana.current >= 18 and tick % 20 == 0: Input.action_press(&"spell_1")


# Steps sideways out of the way of a spore that is coming at her
func _dodge(room: Space) -> bool:
	for child in room.get_children():
		if child is not EnemyShot: continue
		var shot := child as EnemyShot
		var to_her := player.global_position - (shot.global_position - Vector2(0, shot._elevation + 1.0))
		if to_her.length() > 56.0 or to_her.dot(shot._way) <= 0.0 or absf(to_her.cross(shot._way)) > 20.0: continue
		var side := Vector2(-shot._way.y, shot._way.x) * (1.0 if to_her.cross(shot._way) < 0.0 else -1.0)
		var way := Vector2i(int(signf(side.x)), 0) if absf(side.x) > absf(side.y) else Vector2i(0, int(signf(side.y)))
		for one: Vector2i in [way, -way]:
			if room.ground_at(room.cell_at(player.global_position + Vector2(one) * 24.0)) not in [Space.Ground.FLOOR, Space.Ground.ICE]: continue
			_press(one)
			return true
	return false


func her_cell_of() -> Vector2i:
	return queen.space.cell_at(player.global_position)


func _next_pool() -> Vector2:
	var finder := PoolLeapState.new()
	var goal := finder._next_pool(queen)
	finder.free()
	return goal


# Up to the Queen, facing her, and the sword
func _strike(her_cell: Vector2i, queen_cell: Vector2i, tick: int):
	var way := queen.global_position - player.global_position
	var is_in_line := absf(way.y) < 20.0 or absf(way.x) < 20.0
	if is_in_line and way.length() < 56.0:
		var side := Vector2i(int(signf(way.x)), 0) if absf(way.x) > absf(way.y) else Vector2i(0, int(signf(way.y)))
		if player.facing != Vector2(side): _press(side)
		elif tick % 16 == 0: Input.action_press(&"attack")
	elif player.space.ground_at(queen_cell) == Space.Ground.ICE: _go_to(her_cell, Vector2i(her_cell.x, queen_cell.y) if her_cell.y != queen_cell.y else queen_cell)
	elif player.space.ground_at(queen_cell) != Space.Ground.WATER: _go_to(her_cell, queen_cell)
	elif player.mana.current >= 12 and tick % 30 == 0 and absf(way.y) < 20.0:
		if player.facing != Vector2(signf(way.x), 0): _press(Vector2i(int(signf(way.x)), 0))
		else: Input.action_press(&"spell_2")


# Up or down the lane first, then along the row, never over water
func _go_to(from: Vector2i, goal: Vector2i):
	if from.y != goal.y:
		if from.x < LANES[0] and player.space.ground_at(from + Vector2i(0, signi(goal.y - from.y))) != Space.Ground.FLOOR: _press(Vector2i.RIGHT)
		elif from.x > LANES[1] and player.space.ground_at(from + Vector2i(0, signi(goal.y - from.y))) != Space.Ground.FLOOR: _press(Vector2i.LEFT)
		else: _press(Vector2i(0, signi(goal.y - from.y)))
		return
	var way := player.space.center_of(goal) - player.global_position
	if absf(way.y) > 6.0: _press(Vector2i(0, int(signf(way.y))))
	elif absf(way.x) > 4.0: _press(Vector2i(int(signf(way.x)), 0))


func _walk_from(point: Vector2):
	var away := player.global_position - point
	var way := Vector2i(int(signf(away.x)), 0) if absf(away.x) > absf(away.y) else Vector2i(0, int(signf(away.y)))
	var next := player.space.cell_at(player.global_position + Vector2(way) * 24.0)
	if player.space.ground_at(next) == Space.Ground.FLOOR: _press(way)


func _press(way: Vector2i):
	const ACTIONS = {Vector2i.UP: &"move_up", Vector2i.DOWN: &"move_down", Vector2i.LEFT: &"move_left", Vector2i.RIGHT: &"move_right"}
	if ACTIONS.has(way): Input.action_press(ACTIONS[way])


func _release():
	for action: StringName in [&"move_up", &"move_down", &"move_left", &"move_right", &"attack", &"spell_1", &"spell_2"]: Input.action_release(action)
