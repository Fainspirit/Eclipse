extends TestCase

# BOTH: tests random worlds and drawn ones.
#
# Checks the rooms built from generated plans: that every lock can be passed both ways with each
# of its spells, and that whole worlds can be finished

const MAIN = "res://main/main.tscn"
const SPELLS = "res://spells/data/%s.tres"
const LOCK_COLUMN = 1 # Where drawings start in the test room
const ROWS_AROUND = 4 # Of floor, north and south of a lock
const PATIENCE = 420 # Ticks to walk somewhere
const STEPS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const NEVER = "never"

var _generator := WorldGenerator.new()
var _locks: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://world/generator/data/locks.json"))
var _bottom := 0 # The row south of the lock
var _is_back := false # Coming from the north


func _run():
	WorldRun.folder = "user://test_runs_%d" % OS.get_process_id()
	await super()


func _finalize() -> void:
	if not DirAccess.dir_exists_absolute(WorldRun.folder): return
	for file in _files_in(WorldRun.folder): DirAccess.remove_absolute(file)
	for sub_folder in ["runs", ""]: DirAccess.remove_absolute(WorldRun.folder.path_join(sub_folder))


# --- Data ---


func test_every_obstacle_has_a_lock():
	for obstacle in _generator.obstacles:
		_expect(_locks.has(obstacle), true, "a lock for " + obstacle)
		for row in _locks.get(obstacle, []): _expect(row.length(), WorldBuilder.BETWEEN.length(), "width of the lock " + obstacle)


func test_biomes_are_complete():
	var terrain: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://world/generator/data/terrain.json"))
	for biome in _generator.biomes:
		for key in ["tiles", "trees"]:
			if not biome.has(key): continue
			var texture: Texture2D = load("res://assets/art/%s.png" % biome[key])
			_expect(texture.get_size(), Vector2(256, 1728) if key == "tiles" else Vector2(384, 136), "size of the %s of %s" % [key, biome.name])
		for piece in biome.terrain: _expect(terrain.has(piece), true, "%s of %s" % [piece, biome.name])


# --- Locks ---


func test_every_lock_can_be_passed_both_ways():
	for obstacle in _generator.obstacles:
		for way in _generator.obstacles[obstacle]:
			var what := "%s with %s" % [obstacle, way[0]]
			await _open_lock(obstacle)
			await _pass(obstacle, way[0])
			_expect(_row() < ROWS_AROUND, true, what)
			_expect(player.health.current, player.health.maximum, "health after " + what)
			_is_back = true
			await _wait(60)
			await _pass(obstacle, way[0])
			_expect(_row() >= _bottom, true, what + ", back")
			_expect(player.health.current, player.health.maximum, "health after %s, back" % what)
	space.free()


func test_locks_stop_who_has_no_spell():
	for obstacle in _generator.obstacles:
		await _open_lock(obstacle)
		var column: float = {"cliff_with_seed": 0.5, "hidden_block": 1.0}.get(obstacle, 5.0)
		await _walk(column, _bottom)
		if obstacle == "hidden_block":
			await _walk(column, ROWS_AROUND + 2)
			await _roll(Vector2.RIGHT)
		else: for i in 3: await _roll(Vector2.UP)
		await _wait(90)
		_expect(_row() >= ROWS_AROUND, true, obstacle + " without a spell")
	space.free()


func test_opened_gates_stay_open():
	await _open_lock("machine")
	await _pass("machine", "bolt")
	await _wait(400)
	var gate := _find_gate()
	_expect(gate.is_solid(), false, "closed after the power is gone")
	var data := (space as Room).to_data()
	await _open_lock("machine")
	_expect(_find_gate().is_solid(), true, "closed at the start")
	(space as Room).load_data(data)
	_expect(_find_gate().is_solid(), false, "closed after loading")
	space.free()


# --- Worlds ---


# Walks through whole worlds cell by cell, with some locks open. Without an obstacle's spells,
# exactly what lies behind it is out of reach, and there is always a way back
func test_built_worlds_can_be_finished():
	for seed_number in 14:
		var options := {"dungeon_count": 1 + seed_number % 8, "puzzle_spells": 1 + seed_number, "dungeon_chests": 1 + seed_number * 5 % 12, "overworld_chests": 10 + seed_number * 3}
		if seed_number % 3 == 0: options.biomes = [["cave"], ["field"], ["dark_cave", "field"]][seed_number / 3 % 3]
		var plan := _generator.generate(seed_number, options)
		var builder := WorldBuilder.new()
		if not builder.build(plan):
			_expect(false, true, "rooms for seed %d" % seed_number)
			continue
		_check_rooms(plan, builder, "seed %d" % seed_number)


func test_buried_rewards_wait_for_their_guardians():
	var plan := _generator.generate(123, {}) # Has rewards of dungeons under the ground
	var builder := WorldBuilder.new()
	_expect(builder.build(plan), true, "the rooms")
	var found := 0
	for blueprint in builder.rooms:
		if not blueprint.bodies.any(func(body: RoomBlueprint.BodyPlan) -> bool: return body.guarded_by and body.scene == WorldBuilder.BURIED_SCENE): continue
		var room := blueprint.to_room()
		for body in blueprint.bodies:
			if not body.guarded_by: continue
			var prize: Pickup = room.get_node(NodePath(body.name))
			var guard: Body = room.get_node(NodePath(body.guarded_by.name))
			prize.dig_up()
			_expect(prize.is_buried, true, "it stays under the ground")
			guard.free()
			prize.dig_up()
			_expect(prize.is_buried, false, "it comes out once nobody guards it")
			found += 1
		room.free()
	_expect(found > 0, true, "such rewards")


func test_drawn_maps_match_their_plans():
	for plan in _drawn_plans():
		var builder := WorldBuilder.for_plan(plan)
		_expect(builder is MapBuilder, true, "a drawn map for " + plan.name)
		_expect(builder.build(plan), true, "the rooms of " + plan.name)
		_check_rooms(plan, builder, plan.name)
		var taken := {}
		for room in builder.rooms:
			for row in MapBuilder.read_map(plan.map).rooms.filter(func(drawn: Dictionary) -> bool: return drawn.name == room.name)[0].rows: _expect(row.length(), room.size.x, "width of a row of " + room.name)
			for other in builder.rooms: if other != room: _expect(_area_of(room).intersects(_area_of(other)), false, "%s overlaps %s" % [room.name, other.name])
			for body in room.bodies:
				var place := Vector2i(room.position / Space.TILE) + body.cell
				if body.scene.get_file().trim_suffix(".tscn").trim_prefix("placeholder_") not in ["shifter", "zone", "ambush", "revealer", "sequence", "warm_spring"]: _expect(room.ground.get(body.cell, Space.Ground.WALL) != Space.Ground.WALL, true, "%s of %s is free" % [body.name, room.name])
				if body.name.begins_with("Location"): _expect(taken.has(place), false, "%s of %s has a cell of its own" % [body.name, room.name])
				taken[place] = true
			for cell in room.levels: if not Rect2i(Vector2i.ONE, room.size - Vector2i.ONE * 2).has_point(cell): _expect(room.levels[cell], 0, "level at the edge of %s, %s" % [room.name, cell])


func test_the_largest_worlds_can_be_built():
	for biomes in [["cave"], ["cave", "field"]]:
		for seed_number in 5:
			var options := {"biomes": biomes}
			for option in _generator.number_options(): options[option.name] = option.range[1]
			var plan := _generator.generate(seed_number, options)
			var builder := WorldBuilder.new()
			_expect(builder.build(plan), true, "seed %d" % seed_number)
			_expect(builder.places.size(), plan.locations.size(), "locations, seed %d" % seed_number)
			var seen := {}
			for room in builder.rooms: seen[room.position] = true
			_expect(seen.size(), builder.rooms.size(), "different places of rooms")


func test_the_same_plan_gives_the_same_rooms():
	var plan := _generator.generate(5)
	var one := WorldBuilder.new()
	var other := WorldBuilder.new()
	one.build(plan)
	other.build(SaveFile.whole_numbers(JSON.parse_string(JSON.stringify(plan))))
	_expect(other.start, one.start, "start")
	for i in one.rooms.size():
		_expect(other.rooms[i].ground, one.rooms[i].ground, "ground of room %d" % i)
		_expect(other.rooms[i].bodies.map(func(body: RoomBlueprint.BodyPlan) -> String: return body.name + str(body.cell)), one.rooms[i].bodies.map(func(body: RoomBlueprint.BodyPlan) -> String: return body.name + str(body.cell)), "bodies of room %d" % i)


func test_playing_in_built_rooms():
	change_scene_to_file(MAIN)
	await _settle()
	var session: RunSession = root.get_node("RunSession")
	session.console.execute("new_world 42")
	await _settle()
	var run := session.run
	var world: World = current_scene.world
	player = current_scene.player
	_expect(world.find(^"Field"), null, "the hand-made field")
	_expect(world.current_room.name, &"Room1", "first room")
	for location in run.plan.locations:
		var thing := session._thing_at(location)
		_expect(thing != null and thing.has_signal("collected"), true, location.name + " can be collected")
	var chest: Dictionary = run.plan.locations.filter(func(location: Dictionary) -> bool: return location.kind == "chest" and not location.obstacles)[0]
	var holder: RewardHolder = session._thing_at(chest)
	var before := holder.global_position + Vector2(0, 26)
	world._put_player(Vector3(before.x, before.y, 0.0))
	var chest_room := world.current_room.name
	player.facing = Vector2.UP
	await _wait(5)
	await _hold([&"grab"], 2)
	_expect(run.checked, [chest.id] as Array[int], "checked locations")
	await _save_shots(session)
	world._put_player(Vector3(before.x, before.y, 0.0))
	await _wait(5)
	current_scene.saver.save()
	session.restart() # As after dying
	await _settle()
	_expect(session._thing_at(chest).is_taken, true, "the chest is still open")
	_expect(current_scene.world.current_room.name, chest_room, "room after dying")
	session.run = null
	session.restart()
	await _settle()
	_expect(current_scene.world.find(^"Field") != null, true, "the field is back in a normal game")


func test_dungeons_are_inside():
	for seed_number in 6:
		var plan := _generator.generate(seed_number, {"dungeon_count": 1 + seed_number})
		var builder := WorldBuilder.new()
		_expect(builder.build(plan), true, "rooms for seed %d" % seed_number)
		var ways_in := 0
		for room in builder.rooms: ways_in += room.bodies.filter(func(body: RoomBlueprint.BodyPlan) -> bool: return body.scene == "placeholder_gateway").size()
		_expect(ways_in, 1 + seed_number, "ways into dungeons with seed %d" % seed_number)
		for room in builder.rooms:
			for other in builder.rooms:
				if room.area != other.area and room.area.begins_with("Dungeon"): _expect(_area_of(room).grow(4).intersects(_area_of(other)), false, "%s lies beside %s" % [room.area, other.area])


func test_walking_into_dungeons():
	change_scene_to_file(MAIN)
	await _settle()
	var session: RunSession = root.get_node("RunSession")
	session.console.execute("new_world 11 dungeon_count=3")
	await _settle()
	player = current_scene.player
	for room in _all_rooms(current_scene.world):
		if room is not BuiltRoom or not room.has_node(^"Gateway1"): continue
		var gateway: Entrance = room.get_node(^"Gateway1")
		current_scene.world._put_player(Vector3(gateway.global_position.x, gateway.global_position.y + 64, 0))
		await _wait(5)
		await _save_shot("gateway_" + room.name)
		current_scene.world._put_player(Vector3((current_scene.world.find(gateway.leads_to) as Entrance).way_out_place().x, (current_scene.world.find(gateway.leads_to) as Entrance).way_out_place().y - 64, 0))
		await _wait(5)
		await _save_shot("way_out_" + room.name)
	await _use_entrances(current_scene.world)
	session.run = null
	session.restart()
	await _settle()


func test_drawn_bridges_carry():
	if is_instance_valid(space): space.free()
	var blueprint := RoomBlueprint.new(Vector2i(14, 12))
	blueprint.name = "Room"
	blueprint.draw(["..............", ":::====---::::", "..............", "...~~~~ooo...."], Vector2i(0, 4))
	for row in [0, 1, 2, 3, 8, 9, 10, 11]: blueprint.fill(Rect2i(0, row, 14, 1), Space.Ground.FLOOR)
	blueprint.art = load("res://assets/art/field_tiles.png")
	space = blueprint.to_room()
	root.add_child(space)
	player = PLAYER.instantiate()
	player.position = _point(0.0, 5)
	space.admit(player)
	await _wait(3)
	await _walk(11.0, 5)
	_expect(space.cell_at(player.global_position), Vector2i(12, 5), "cell past the bridges")
	_expect(player.health.current, player.health.maximum, "health past the bridges")
	space.free()


func test_playing_a_drawn_map():
	for plan in _drawn_plans():
		change_scene_to_file(MAIN)
		await _settle()
		var session: RunSession = root.get_node("RunSession")
		session.console.execute("play_world %s 3" % plan.name)
		await _settle()
		_expect(session.run != null, true, "a run of " + plan.name)
		if not session.run: continue
		player = current_scene.player
		for location in session.run.plan.locations:
			var thing := session._thing_at(location)
			_expect(thing != null and thing.has_signal("collected"), true, location.name + " can be collected")
		await _use_entrances(current_scene.world)
		await _save_map_shots(session)
		session.run = null
		session.restart()
		await _settle()


# Where one side of an edge is open and the other isn't, she meets a wall nobody sees
func test_edges_match_on_both_sides():
	var plans := _drawn_plans()
	for seed_number in 4: plans.append(_generator.generate(seed_number))
	for plan: Dictionary in plans:
		var builder := WorldBuilder.for_plan(plan)
		_expect(builder.build(plan), true, "the rooms")
		for room in builder.rooms:
			for other in builder.rooms:
				for way: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN]:
					for cell in _shared_edge(room, other, way):
						var beyond := cell + _area_of(room).position + way - _area_of(other).position
						var is_open: bool = room.ground.get(cell) != Space.Ground.WALL
						_expect(other.ground.get(beyond) != Space.Ground.WALL, is_open, "open at %s of %s, beyond %s of %s" % [beyond, other.name, cell, room.name])
						if is_open: _expect([room.levels.get(cell, 0), other.levels.get(beyond, 0)], [0, 0], "levels at %s of %s" % [cell, room.name])


func test_she_never_arrives_in_something_solid():
	change_scene_to_file(MAIN)
	await _settle()
	var session: RunSession = root.get_node("RunSession")
	session.console.execute("play_world old_kingdom 3")
	await _settle()
	var world: World = current_scene.world
	player = current_scene.player
	var before := player.global_position
	for room in session._builder.rooms:
		for other in session._builder.rooms:
			for way: Vector2i in STEPS:
				for cell in _shared_edge(room, other, way):
					if room.ground.get(cell) != Space.Ground.FLOOR: continue
					var middle := room.position + (Vector2(cell) + Vector2(0.5, 0.5)) * Space.TILE
					for shift: float in [-10.0, 0.0, 10.0]:
						player.global_position = middle + Vector2(way.y, way.x) * shift
						var arrival := world._arrival_in(world.room_named(other.name), player.global_position)
						_expect(arrival != Vector2.INF, true, "a place to arrive from %s of %s in %s" % [cell, room.name, other.name])
	player.global_position = before
	session.run = null
	session.restart()
	await _settle()


func test_stairs_lead_up_to_something():
	for plan: Dictionary in _drawn_plans() + range(10).map(func(number: int) -> Dictionary: return _generator.generate(number)):
		var builder := WorldBuilder.for_plan(plan)
		builder.build(plan)
		for room in builder.rooms:
			for cell: Vector2i in room.ground:
				if room.ground[cell] != Space.Ground.STAIRS: continue
				var top := cell + Vector2i.UP
				var level: int = room.levels.get(cell, 0) + 1
				_expect(room.levels.get(top, 0) == level or room.bridges.get(top, 0) == level, true, "stairs at %s of %s lead up" % [cell, room.name])


func test_doorways_fit_what_they_are_in():
	for plan: Dictionary in _drawn_plans():
		var builder := WorldBuilder.for_plan(plan)
		builder.build(plan)
		for room in builder.rooms:
			for body in room.bodies:
				if body.scene not in MapBuilder.LEVELS_BEHIND: continue
				var level: int = room.levels.get(body.cell, 0)
				_expect(body.cell.y >= 2, true, "%s of %s has room for its top" % [body.name, room.name])
				for x in range(-1, 2):
					var behind := body.cell + Vector2i(x, -1)
					var is_wall: bool = room.ground.get(behind, Space.Ground.WALL) == Space.Ground.WALL
					var rise: int = room.levels.get(behind, 0) - level
					_expect(rise >= 0 if is_wall else rise >= 2, true, "%s of %s has high enough land behind it" % [body.name, room.name])


func test_guardians_keep_rewards_shut():
	change_scene_to_file(MAIN)
	await _settle()
	var session: RunSession = root.get_node("RunSession")
	session.console.execute("play_world old_kingdom 3")
	await _settle()
	var world: World = current_scene.world
	player = current_scene.player
	player.health.raise_maximum(30)
	for location in session.run.plan.locations:
		if location.kind != "reward": continue
		var holder: RewardHolder = session._thing_at(location)
		var boss := holder.guard as Boss
		_expect(boss != null and boss.title != "", true, location.name + " has a guardian")
		if not boss: continue
		var before := boss.global_position + Vector2(0, 100)
		world._put_player(Vector3(before.x, before.y, 0.0))
		await _wait(100)
		await _save_shot("boss_" + boss.kind)
		_expect(boss.is_awake, true, boss.title + " notices her")
		_expect(current_scene.hud._boss_title, boss.title, "title above the health bar")
		_expect(holder.take(), null, "what she can take from " + location.name)
		_expect(holder.is_taken, false, location.name + " is still full")
		if boss is EmberLord: boss.spend() # Nothing hurts him before
		boss.hurt(99)
		await _wait(5)
		_expect(holder.is_sealed(), false, location.name + " is sealed after the fight")
		holder.take()
		_expect(location.id in session.run.checked, true, location.name + " can be taken then")
		player.health.heal(99)
	session.run = null
	session.restart()
	await _settle()


# --- Helpers ---


# Pre-made worlds with a drawn map
func _drawn_plans() -> Array:
	var plans := []
	for file in _files_in("res://world/generator/worlds"):
		var plan := _generator.complete(WorldRun.read_world(file.get_file().get_basename()))
		if plan.has("map"): plans.append(plan)
	return plans


# Cells of a room that touch the other one on that side
func _shared_edge(room: RoomBlueprint, other: RoomBlueprint, way: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var area := _area_of(room)
	var beyond := _area_of(other)
	if room == other or not Rect2i(area.position + way, area.size).intersects(beyond): return cells
	for i in area.size.y if way.x else area.size.x:
		var cell := Vector2i(area.size.x - 1 if way.x > 0 else 0, i) if way.x else Vector2i(i, area.size.y - 1 if way.y > 0 else 0)
		if beyond.has_point(area.position + cell + way): cells.append(cell)
	return cells


func _area_of(room: RoomBlueprint) -> Rect2i:
	return Rect2i(Vector2i(room.position / Space.TILE), room.size)


# Regions by the names of their rooms, for dungeons with files of their own
func _dungeon_rooms(plan: Dictionary) -> Dictionary:
	var regions := {}
	for file in MapBuilder.dungeon_files(plan.map) if plan.has("map") else PackedStringArray():
		var dungeon := MapBuilder.read_dungeon(file)
		for room in dungeon.rooms: regions[room.name] = dungeon.plan.regions[0].name
	return regions


# That exactly what the plan says is out of reach without an obstacle's spells. Drawn dungeons are left to dungeon_test.gd,
# which plays them; here only their doors count
func _check_rooms(plan: Dictionary, builder: WorldBuilder, what: String):
	_expect(builder.places.size(), plan.locations.size(), "locations in the rooms of " + what)
	for location in plan.locations:
		if location.kind != "reward": continue
		for room in builder.rooms: for body in room.bodies: if body.name == "Location%d" % int(location.id): _expect(body.guarded_by != null, true, "%s has a guardian, %s" % [location.name, what])
	var map := WorldMap.new(builder, _dungeon_rooms(plan))
	var others: Array = plan.locations.filter(func(location: Dictionary) -> bool: return not location.get("is_drawn", false))
	var everywhere := map.reach([], false)
	var ids: Array = others.map(func(location: Dictionary) -> int: return int(location.id))
	var own := func(found: Array) -> Array: return found.filter(func(id: int) -> bool: return id in ids) # Not those a dungeon's file adds to the world
	_expect(own.call(map.found_in(everywhere)).size(), others.size(), "reachable locations, " + what)
	var ways_back := map.reach([], true)
	_expect(everywhere.keys().filter(func(cell: Vector2i) -> bool: return not ways_back.has(cell)).size(), 0, "cells without a way back, " + what)
	for obstacle in plan.obstacles:
		var expected: Array = others.filter(func(location: Dictionary) -> bool: return obstacle not in _obstacles_before(plan, location)).map(func(location: Dictionary) -> int: return int(location.id))
		expected.sort()
		var reached := map.reach([obstacle], false)
		_expect(own.call(map.found_in(reached)), expected, "locations without %s, %s" % [obstacle, what])
		for region in map.regions(): # By any of its doors, as some only show once she comes out of them
			var is_reached: bool = map.doors.keys().any(func(door: Vector2i) -> bool: return map.doors[door] == region and reached.has(door))
			_expect(is_reached, obstacle not in _obstacles_before(plan, {"obstacles": [], "region": region}), "the way to %s without %s" % [region, obstacle])


# Walks into every one, which has to end at the other side, on the ground there
func _use_entrances(world: World):
	for room in _all_rooms(world):
		if room is not BuiltRoom: continue
		for entrance in room.get_children():
			if not is_instance_valid(entrance) or entrance is not Entrance or not entrance.visible or _is_covered(entrance): continue # Some only show after a fight
			var other: Entrance = world.find(NodePath(entrance.leads_to))
			var before: Vector2 = entrance.global_position - entrance.way_in * 4.0 if entrance.way_in else entrance.way_out_place()
			player.health.heal(99)
			world._put_player(Vector3(before.x, before.y, entrance.elevation))
			var way: Vector2 = entrance.way_in if entrance.way_in else Vector2.UP
			await _hold([&"move_up" if way == Vector2.UP else &"move_down"], 12)
			await _wait(30)
			var what := "%s/%s" % [room.name, entrance.name]
			_expect(world.current_room, other.get_parent(), "room behind " + what)
			_expect(player.global_position.distance_to(other.way_out_place()) < 40.0, true, "place behind " + what)
			_expect(player.elevation, other.elevation, "height behind " + what)


# Such as by a hammer that lies still until the forge runs
func _is_covered(entrance: Entrance) -> bool:
	return entrance.space.bodies.any(func(body: Body) -> bool: return body is Hammer and body.is_solid() and body.bounds().has_point(entrance.global_position))


# Every room in parts as large as the view
func _save_map_shots(session: RunSession):
	if not _shots_folder: return
	var world: World = current_scene.world
	player.health.raise_maximum(5)
	for room in _all_rooms(world):
		if room is not BuiltRoom: continue
		var parts := Vector2i((room.size / world.view_size).ceil())
		for part in parts.x * parts.y:
			var middle: Vector2 = room.position + (Vector2(part % parts.x, part / parts.x) + Vector2(0.5, 0.5)) * room.size / Vector2(parts)
			world._put_player(Vector3(middle.x, middle.y, 0.0))
			await _wait(2)
			await _save_shot("%s_%d" % [room.name, part])


func _save_shots(session: RunSession):
	if not _shots_folder: return
	var world: World = current_scene.world
	player.health.raise_maximum(5)
	for room in _all_rooms(world):
		if room is not BuiltRoom: continue
		for plot in 6:
			var middle: Vector2 = room.position + Vector2((plot % 3) * 18 + 9, (plot / 3) * 32 + [8, 25][plot % 2]) * Space.TILE
			world._put_player(Vector3(middle.x, middle.y, 0.0))
			await _wait(2)
			await _save_shot("%s_%d" % [room.name, plot])
	var place := session._builder.start
	world._put_player(Vector3(place.x, place.y, 0.0))


func _settle():
	await process_frame
	await process_frame
	await _wait(5)


# What stands before a location: its own obstacles, and those of its region and the ones before
func _obstacles_before(plan: Dictionary, location: Dictionary) -> Array:
	var found: Array = location.obstacles.duplicate()
	var region_name: String = location.region
	while region_name:
		for region in plan.regions:
			if region.name != region_name: continue
			found.append_array(region.obstacles)
			region_name = region.from
			break
	return found


# A room with only this lock, and the player south of it
func _open_lock(obstacle: String):
	if is_instance_valid(space): space.free()
	var rows: Array = _locks[obstacle]
	_bottom = ROWS_AROUND + rows.size()
	var blueprint := RoomBlueprint.new(Vector2i(12, _bottom + ROWS_AROUND))
	blueprint.fill(Rect2i(Vector2i.ZERO, blueprint.size), Space.Ground.WALL)
	blueprint.fill(Rect2i(LOCK_COLUMN, 1, 10, blueprint.size.y - 2), Space.Ground.FLOOR)
	blueprint.draw(rows, Vector2i(LOCK_COLUMN, ROWS_AROUND), obstacle)
	blueprint.name = "Room"
	blueprint.art = load("res://assets/art/cave_tiles.png")
	space = blueprint.to_room()
	root.add_child(space)
	player = PLAYER.instantiate()
	player.position = _point(5.0, _bottom + 1)
	space.admit(player)
	_is_back = false
	await _wait(3)


# To the other side, as a player who knows how would do it
func _pass(obstacle: String, spell: String):
	var ahead := Vector2.DOWN if _is_back else Vector2.UP
	var near := ROWS_AROUND - 1 if _is_back else _bottom
	var far := _bottom if _is_back else ROWS_AROUND - 1
	match obstacle:
		"cliff_with_seed":
			if _is_back: for place in [[8.5, near], [8.5, near + 5], [5.5, near + 5], [5.5, near + 3], [0.5, near + 3]]: await _walk(place[0], place[1])
			else:
				await _walk(0.0, near - 2)
				await _cast(spell, ahead)
				for place in [[0.0, near - 4], [5.5, near - 4], [5.5, near - 2], [8.5, near - 2]]: await _walk(place[0], place[1])
			await _walk(0.5 if _is_back else 8.5, far)
		"hidden_block":
			await _cast(spell, ahead)
			var path := [[0.5, near], [0.5, near - 3], [0.5, near - 4], [6.5, near - 4], [6.5, near - 2], [8.5, near - 2], [8.5, far]]
			if _is_back: path = [[8.5, near], [8.5, near + 5], [6.5, near + 5], [6.5, near + 3], [0.5, near + 3], [0.5, far]]
			for place in path: await _walk(place[0], place[1])
		"unlit_torch", "machine", "buried_treasure":
			if not _is_back:
				for column: float in {"unlit_torch": [2.0, 7.0], "machine": [2.0], "buried_treasure": [2.0]}[obstacle]:
					await _walk(column, near)
					await _cast(spell, ahead)
				await _wait(60)
				await _walk(4.5, near)
			await _walk(4.5, near)
			await _walk(4.5, far)
		_:
			var column := 4.0 if spell in ["hook", "grow"] else 4.5 if obstacle in ["cracked_wall", "boulder"] else 5.5
			var edge: float = near
			if obstacle == "wide_gap_with_post":
				await _walk(6.0, near)
				edge = near - ahead.y * 0.0 + ahead.y * 2.0
				await _walk(6.0, edge)
			if spell == "blink": edge += ahead.y * (0.15 if obstacle == "wide_gap_with_post" else 1.15)
			await _walk(column, edge)
			await _cast(spell, ahead)
			if spell == "parch": for i in 3:
				await _walk(column, near + ahead.y * (i + 1) * 1.5)
				await _cast(spell, ahead)
			if spell == "hook": await _walk(6.0, _row())
			await _walk(player.global_position.x / Space.TILE - 0.5 - LOCK_COLUMN, far)


func _cast(file: String, facing: Vector2):
	if file == "sea_dragon" and player.is_sea_dragon(): return # Casting it again would end it
	player.facing = facing
	await _wait(1)
	player.spellbook.cast(load(SPELLS % file), player)
	await _wait(45)


# First to the column, then to the row. Columns count from the west side of the lock
func _walk(column: float, row: float):
	var goal := _point(column, row)
	for axis in 2:
		var ways: Array = [[&"move_left", &"move_right"], [&"move_up", &"move_down"]][axis]
		for i in PATIENCE:
			var rest := goal[axis] - player.global_position[axis]
			if absf(rest) < 3.0: break
			var action: StringName = ways[1 if rest > 0.0 else 0]
			Input.action_press(action)
			await physics_frame
			Input.action_release(action)
	await _wait(2)


func _roll(way: Vector2):
	player.facing = way
	player.roll()
	await _wait(60)


func _point(column: float, row: float) -> Vector2:
	return Vector2(LOCK_COLUMN + column + 0.5, row + 0.5) * Space.TILE


func _row() -> int:
	return space.cell_at(player.global_position).y


func _find_gate() -> Gate:
	return space.bodies.filter(func(body: Body) -> bool: return body is Gate)[0]


# Which cells of a whole world lead to which, and through what
class WorldMap:
	const CLOSED = ["placeholder_cracked_rock", "placeholder_boulder", "placeholder_gate"]
	const OPEN = ["placeholder_cave_mouth", "placeholder_house_door", "placeholder_gateway", "placeholder_way_out", "placeholder_stairwell", "placeholder_vine_seed", "placeholder_bridge_start", "placeholder_golden_scale", "placeholder_dead_roots", "placeholder_herd_boar", "placeholder_slime", "placeholder_horned_slime", "placeholder_bat", "placeholder_quest_trigger", "placeholder_dust_motes", "placeholder_bush", "placeholder_golden_scales_5", "placeholder_golden_scales_10", "placeholder_heart", "placeholder_mana_orb"] # The sword cuts bushes

	var doors: Dictionary[Vector2i, String] = {} # To the regions of dungeons

	var _start: Vector2i
	var _places: Dictionary[Vector2i, int] = {} # Locations
	var _buried: Dictionary[Vector2i, bool] = {}
	var _next: Array[Dictionary] = [{}, {}] # Forward and back: cell to [cell, obstacle or nothing] pairs
	var _ground: Dictionary[Vector2i, Space.Ground] = {}
	var _level: Dictionary[Vector2i, int] = {}
	var _needs: Dictionary[Vector2i, String] = {}
	var _seeds: Dictionary[Vector2i, bool] = {}


	func _init(builder: WorldBuilder, dungeon_rooms := {}) -> void:
		_start = Vector2i((builder.start / Space.TILE).floor())
		var rooms := builder.rooms.filter(func(room: RoomBlueprint) -> bool: return not dungeon_rooms.has(room.name))
		for room: RoomBlueprint in rooms:
			var corner := Vector2i(room.position / Space.TILE)
			for cell in room.ground:
				var here := corner + cell
				_ground[here] = room.ground[cell]
				_level[here] = room.bridges.get(cell, room.levels.get(cell, 0))
				if room.bridges.has(cell): _ground[here] = Space.Ground.FLOOR
				elif room.ground[cell] in [Space.Ground.WATER, Space.Ground.PIT]: _needs[here] = room.lock_at.get(cell, NEVER) if room.lock_at.get(cell, "") != "hidden_block" else NEVER # Besides the blocks
			for body in room.bodies:
				var here := corner + body.cell
				if body.name.begins_with("Location"):
					_places[here] = body.name.to_int()
					if body.properties.get("is_buried", false): _buried[here] = true
				if body.scene == "placeholder_vine_seed": _seeds[here] = true
				if _opens_for_quest(room, body): continue
				if body.scene == "placeholder_hidden_block": _level[here] = 1
				if body.scene == "placeholder_hidden_block": _needs[here] = "hidden_block"
				elif body.scene in CLOSED: _needs[here] = room.lock_at.get(body.cell, NEVER)
				elif body.scene not in OPEN: _needs[here] = NEVER
		for cell in _ground:
			for step in STEPS: _connect(cell, cell + step, step)
		for room: RoomBlueprint in rooms:
			for body in room.bodies:
				if not body.properties.has("leads_to"): continue
				var door := Vector2i(room.position / Space.TILE) + body.cell
				var region: String = dungeon_rooms.get(body.properties.leads_to.get_slice("/", 0), "")
				if region: doors[door] = region
				else: _lead(door, _way_out_of(builder, body.properties.leads_to))


	func regions() -> Array:
		var found := {}
		for door in doors: found[doors[door]] = true
		return found.keys()


	# Whoever is asked for something is in the same room, and anyone can do it
	func _opens_for_quest(room: RoomBlueprint, body: RoomBlueprint.BodyPlan) -> bool:
		var triggers: Array = body.links.get("triggers", [])
		return triggers.size() > 0 and triggers.all(func(trigger: String) -> bool: return room.bodies.any(func(other: RoomBlueprint.BodyPlan) -> bool: return other.name == trigger and other.scene == "placeholder_quest_trigger"))


	# Where someone comes out of an entrance
	func _way_out_of(builder: WorldBuilder, path: String) -> Vector2i:
		for room in builder.rooms:
			for body in room.bodies:
				if path == room.name + "/" + body.name: return Vector2i(room.position / Space.TILE) + body.cell + (Vector2i.DOWN if body.scene == "placeholder_stairwell" else Vector2i.ZERO)
		return Vector2i.MAX # Leads nowhere


	func _lead(from: Vector2i, to: Vector2i):
		_next[0].get_or_add(from, []).append([to, "", ""])
		_next[1].get_or_add(to, []).append([from, "", ""])


	# The cells she can get to when these obstacles stop her. Back: the cells she can come from
	func reach(obstacles: Array, is_back: bool) -> Dictionary:
		var next := _next[1 if is_back else 0]
		var found := {_start: true}
		var queue: Array[Vector2i] = [_start]
		while queue:
			for way in next.get(queue.pop_back(), []):
				if found.has(way[0]) or way[1] in obstacles or way[2] in obstacles: continue
				found[way[0]] = true
				queue.append(way[0])
		return found if "buried_treasure" not in obstacles else found.merged({NEVER: true})


	func found_in(cells: Dictionary) -> Array:
		var found := []
		for place in _places:
			var is_found := cells.has(place) and not cells.has(NEVER) if _buried.has(place) else STEPS.any(func(step: Vector2i) -> bool: return cells.has(place + step))
			if is_found: found.append(_places[place])
		found.sort()
		return found


	func _connect(from: Vector2i, to: Vector2i, step: Vector2i):
		if not _ground.has(to) or _ground[to] == Space.Ground.WALL or _ground[from] == Space.Ground.WALL: return
		var needs: String = _needs.get(to, "")
		var climbing := ""
		if NEVER in [needs, _needs.get(from, "")]: return
		var rise := _level[to] - _level[from]
		if rise > 0:
			if step != Vector2i.UP or rise > 1: return
			if _seeds.has(from): climbing = "cliff_with_seed"
			elif _ground[from] != Space.Ground.STAIRS: return
		_next[0].get_or_add(from, []).append([to, needs, climbing])
		_next[1].get_or_add(to, []).append([from, _needs.get(from, ""), climbing])
