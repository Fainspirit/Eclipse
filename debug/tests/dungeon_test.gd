extends TestCase

# Plays every dungeon of the drawn maps as its file says in `solution`, with real walking, pushing and spells. Also checks its
# `areas`: that no choice of doors to spend keys on ever locks her out of what the plan says she can get. Options after `--`:
# --dungeon=<file name part>, --log prints every step, --shots=<folder> takes pictures of all rooms and at `shot` steps, and --pictures
# stops after those of the rooms (tools/maps/room_pictures.py puts them together).
# The steps are explained in maps/CLAUDE.md

const MAIN = "res://main/main.tscn"
const SPELLS = "res://spells/data/%s.tres"
const WAYS: Dictionary[String, Vector2i] = {"up": Vector2i.UP, "down": Vector2i.DOWN, "left": Vector2i.LEFT, "right": Vector2i.RIGHT}
const PATIENCE = 90 # Ticks to walk one cell
const DROP_COST = 30 # Steps she rather walks than jump off a ledge
const FLOORS = [Space.Ground.FLOOR, Space.Ground.PUDDLE, Space.Ground.ICE, Space.Ground.WEAK, Space.Ground.STAIRS]
const KEYS = ["small", "big"]

var world: World
var _wanted := ""
var _is_logging := false
var _is_only_looking := false
var _spells_of := {} # By item name
var _generator := WorldGenerator.new()
var _dungeon: Dictionary
var _used := {} # Spells cast so far
var _where := "" # The step, for messages
var _has_failed := false


func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--dungeon="): _wanted = argument.trim_prefix("--dungeon=")
		if argument == "--log": _is_logging = true
		if argument == "--pictures": _is_only_looking = true
	for item in _generator.items: if item.gives.has("spell"): _spells_of[item.name] = item.gives.spell
	super()


func test_dungeons_can_be_solved():
	for file in _files(): await _solve(file)


func test_keys_never_lock_her_out():
	for file in _files():
		_dungeon = MapBuilder.read_dungeon(file)
		var doors := 0
		var keys := 0
		for room: Dictionary in _dungeon.rooms:
			for body: Dictionary in room.get("bodies", []):
				doors += int(body.scene == "placeholder_key_door")
				keys += int(body.scene in ["placeholder_small_key", "placeholder_key_chest"] and body.get("with", {}).get("reward", {}).get("key", "small") == "small")
		_expect(keys, doors, "small keys for its doors, " + _dungeon.name)
		_check_areas()


func test_plans_match_the_dungeons():
	for file in _files():
		var dungeon := MapBuilder.read_dungeon(file)
		var ids := []
		for room: Dictionary in dungeon.rooms: ids.append_array(room.get("locations", {}).keys())
		for room: Dictionary in dungeon.get("adds", {}).values(): ids.append_array(room.get("locations", {}).keys())
		var planned: Array = dungeon.plan.locations.map(func(location: Dictionary) -> String: return str(int(location.id)))
		ids.sort()
		planned.sort()
		_expect(ids, planned, "locations of " + dungeon.name)


func _files() -> Array:
	var found := []
	for map in DirAccess.get_directories_at(MapBuilder.MAPS):
		for file in MapBuilder.dungeon_files(map): if not _wanted or file.get_file().contains(_wanted): found.append(file)
	return found


# --- Keys ---


# Tries every order of opening doors with small keys, with just the spells that each location needs
func _check_areas():
	for location: Dictionary in _dungeon.plan.locations:
		for spells in _ways_to(location):
			var seen := {}
			var waiting := [{}]
			while waiting:
				var opened: Dictionary = waiting.pop_back()
				var state := _explore(opened, spells)
				if state.found.has(str(int(location.id))): continue
				if not state.doors or state.keys <= 0:
					_expect(false, true, "%s: %s can be reached with %s after opening %s" % [_dungeon.name, location.name, spells, opened.keys()])
					return
				for door in state.doors:
					var next := opened.merged({door: true})
					var names := next.keys()
					names.sort()
					if seen.has(str(names)): continue
					seen[str(names)] = true
					waiting.append(next)


# Sets of spells that the plan says are enough
func _ways_to(location: Dictionary) -> Array:
	var sets := [[]]
	for obstacle in _obstacles_of(location):
		var longer := []
		for way in _generator.ways_of(obstacle): for spells in sets: longer.append(spells + way)
		sets = longer
	return sets


func _obstacles_of(location: Dictionary) -> Array:
	var found: Array = location.obstacles.duplicate()
	var region_name: String = location.region
	while region_name:
		var here: Array = _dungeon.plan.regions.filter(func(region: Dictionary) -> bool: return region.name == region_name)
		if not here: break
		found.append_array(here[0].obstacles)
		region_name = here[0].from
	return found + _dungeon.plan.get("before", []) # What the way to the dungeon needs


# What she gets with these doors open: things found, keys left over, and doors in reach that need one
func _explore(opened: Dictionary, spells: Array) -> Dictionary:
	var found := {}
	var there := {_dungeon.areas.keys()[0]: true}
	var doors := []
	var has_changed := true
	while has_changed:
		has_changed = false
		doors.clear()
		for area: String in there.keys():
			var data: Dictionary = _dungeon.areas[area]
			for thing in data.get("holds", []):
				var parts: Array = thing if thing is Array else [thing]
				var thing_name := str(parts[0]) if parts[0] is String else str(int(parts[0]))
				var mark := thing_name + "@" + area if thing_name in KEYS else thing_name
				if found.has(mark) or not _has_all(parts.slice(1), found, spells): continue
				found[mark] = true
				if thing_name == "big": found.big = true
				has_changed = true
			for next: String in data.get("ways", {}):
				if there.has(next): continue
				_expect(_dungeon.areas.has(next), true, "an area called " + next)
				var needs: Array = data.ways[next]
				var door := "%s-%s" % [area, next]
				if not _has_all(needs.filter(func(need: String) -> bool: return need != "small"), found, spells): continue
				if "small" in needs and not opened.has(door):
					doors.append(door)
					continue
				there[next] = true
				has_changed = true
	return {"found": found, "keys": found.keys().filter(func(thing: String) -> bool: return thing.begins_with("small@")).size() - opened.size(), "doors": doors.duplicate()}


func _has_all(needs: Array, found: Dictionary, spells: Array) -> bool:
	return needs.all(func(need: String) -> bool: return Array(need.split("|")).any(func(one: String) -> bool: return one in spells or found.has(one)))


# --- Solutions ---


func _solve(file: String):
	_dungeon = MapBuilder.read_dungeon(file)
	_used.clear()
	_has_failed = false
	_where = "start"
	change_scene_to_file(MAIN)
	await _settle()
	world = current_scene.world
	player = current_scene.player
	var builder := MapBuilder.new()
	_expect(builder.build_dungeon(_dungeon), true, "the rooms of " + _dungeon.name)
	var rooms: Array[Room] = []
	for blueprint in builder.rooms: rooms.append(blueprint.to_room())
	world.use_rooms(rooms, builder.start)
	player.spellbook.forget_all()
	player.health.raise_maximum(5)
	player.hurtbox.process_mode = Node.PROCESS_MODE_DISABLED
	for spell in _dungeon.plan.get("starts_with", []): player.spellbook.learn(load(SPELLS % spell))
	await _wait(5)
	_calm()
	if _shots_folder: await _take_pictures()
	if _is_only_looking: return
	for i in _dungeon.solution.size():
		var step: String = _dungeon.solution[i]
		if step.begins_with("#"): continue
		_where = "%s, step %d (%s) in %s at %s" % [_dungeon.name, i, step, world.current_room.name, _cell()]
		if _is_logging: print(_where)
		await _do(step.split(" ", false))
		player.health.heal(99)
		if _has_failed: break
	if _has_failed:
		if _shots_folder: await _save_shot("failed_" + file.get_file().get_basename())
		return
	for location: Dictionary in _dungeon.plan.locations:
		var thing := _thing(int(location.id)) # A pickup is gone once it is taken
		_expect(thing == null or thing.is_taken, true, "%s was taken in the solution of %s" % [location.name, _dungeon.name])


func _take_pictures():
	var before := Vector3(player.global_position.x, player.global_position.y, player.elevation)
	current_scene.hud.hide()
	for room in world.get_children():
		if room is not BuiltRoom: continue
		for child in room.get_children(): if child is Darkness: child.hide()
		var parts := Vector2i((room.size / world.view_size).ceil())
		for part in parts.x * parts.y:
			@warning_ignore("integer_division")
			var middle: Vector2 = room.position + (Vector2(part % parts.x, part / parts.x) + Vector2(0.5, 0.5)) * room.size / Vector2(parts)
			world._put_player(Vector3(middle.x, middle.y, 0.0))
			player.hide()
			await _wait(2)
			var corner: Vector2 = world.camera.global_position - room.position
			await _save_shot("%s@%d,%d" % [room.name, corner.x, corner.y])
	player.show()
	current_scene.hud.show()
	world._put_player(before)
	await _wait(5)


func _do(words: PackedStringArray):
	var way := WAYS.get(words[-1], Vector2i.ZERO) as Vector2i
	match words[0]:
		"go": await _go(Vector2i(words[1].to_int(), words[2].to_int()), words[3].to_int() if words.size() > 3 else -1)
		"travel":
			var room := world.get_node_or_null(words[1]) as Room
			_check(room != null, "there is no such room")
			if room: world._put_player(Vector3(room.position.x + (words[2].to_int() + 0.5) * Space.TILE, room.position.y + (words[3].to_int() + 0.5) * Space.TILE, room.level_at(Vector2i(words[2].to_int(), words[3].to_int())) * Space.TILE))
			await _wait(3)
			_calm()
		"knows": _check(player.journal.knows(words[1]), "she doesn't know that")
		"face":
			player.facing = way
			await _wait(1)
		"cast": await _cast(words[1], WAYS.get(words[2], Vector2i.ZERO) if words.size() > 2 else Vector2i.ZERO, words[3].to_int() if words.size() > 3 else 45)
		"push": await _push(words)
		"hit":
			await _go_beside(_find(words[1]))
			player.swing_sword()
			await _wait(40)
		"use", "carry":
			await _go_beside(_find(words[1]))
			await _hold([&"grab"], 2)
			await _talk(words[2].to_int() if words.size() > 2 else 0)
			if words[0] == "carry": _check(player.carrying != null, "she carries nothing")
		"put":
			player.facing = way
			await _wait(1)
			await _hold([&"grab"], 2)
			await _wait(30)
		"throw":
			Input.action_press(_action(way))
			await _wait(2)
			await _hold([&"grab"], 2)
			Input.action_release(_action(way))
			await _wait(60)
		"take": await _take(words[1].to_int())
		"touch":
			var goal := _find(words[1])
			await _go(world.current_room.cell_at(goal.global_position))
		"enter": await _enter(_find(words[1]))
		"cross", "drop":
			if words.size() > 2: await _go(Vector2i(words[1].to_int(), words[2].to_int()))
			await _leave_room(way)
		"roll":
			player.facing = way
			Input.action_press(_action(way))
			await _hold([&"roll"], 1)
			await _wait(16)
			Input.action_release(_action(way))
			await _wait(4)
		"hold": await _hold([_action(WAYS[words[1]])], words[2].to_int())
		"wait": await _wait(words[1].to_int())
		"defeat":
			for body in world.current_room.get_children(): if body is Enemy and (words[1] == "all" or body.name == words[1]): body.health.damage(999)
			await _wait(10)
		"learn": player.spellbook.learn(load(SPELLS % words[1])) # One from elsewhere, for what needs it
		"wake": _find(words[1]).process_mode = Node.PROCESS_MODE_INHERIT
		"expect": _check(_state_of(words[1]) == words[2], "%s is %s" % [words[1], _state_of(words[1])])
		"room": _check(world.current_room.name == words[1], "she is somewhere else")
		"blocked": _check(_find_path(Vector2i(words[1].to_int(), words[2].to_int()), -1).is_empty(), "there is a way")
		"barred": await _try_to_get_across(words[1], WAYS[words[2]])
		"shot": await _save_shot(words[1])
		"back": # The way out for who is stuck
			world.return_to_entrance()
			await _wait(5)
			_calm()
		_: _check(false, "no such step")


func _check(is_fine: bool, problem: String):
	if is_fine or _has_failed: return
	_has_failed = true
	_expect(problem, "", _where + ", now at %s" % _cell())


func _cell() -> Vector2i:
	return world.current_room.cell_at(player.global_position)


func _action(way: Vector2i) -> StringName:
	return StringName("move_" + WAYS.find_key(way))


func _find(body_name: String) -> Body:
	var body := world.current_room.get_node_or_null(NodePath(body_name)) as Body
	_check(body != null, "there is no " + body_name)
	return body


func _thing(id: int) -> Node:
	return world.find_child("Location%d" % id, true, false)


func _state_of(body_name: String) -> String:
	var body := world.current_room.get_node_or_null(NodePath(body_name)) as Body
	if not body or body.is_queued_for_deletion(): return "gone"
	if not body.visible and body is not Gate: return "hidden"
	if body is Gate: return "closed" if body.is_solid() else "open"
	if body is Trigger: return "on" if body.is_on else "off"
	return "there"


# Enemies stand still, so only the puzzles count
func _calm():
	for body in world.current_room.get_children(): if body is Enemy: body.process_mode = Node.PROCESS_MODE_DISABLED


func _cast(spell: String, way: Vector2i, ticks: int):
	var known := player.spellbook.known.any(func(other: Spell) -> bool: return other.resource_path == SPELLS % spell)
	_check(known, "she doesn't know it")
	if not known: return
	_used[spell] = true
	if way: player.facing = way
	await _wait(1)
	player.spellbook.cast(load(SPELLS % spell), player)
	await _wait(ticks)


# push <way>, or push <name> <way> [cells]. Things on ice slide until they lie still
func _push(words: PackedStringArray):
	var at := 1 if WAYS.has(words[1]) else 2
	var way: Vector2i = WAYS[words[at]]
	var count := words[at + 1].to_int() if words.size() > at + 1 else 1
	var body: Body
	if at == 2:
		body = _find(words[1])
		if not body: return
		await _go(world.current_room.cell_at(body.global_position) - way)
	else:
		player.facing = way
		var ahead := player._solid_bodies_ahead(14.0)
		_check(not ahead.is_empty(), "there is nothing to push")
		if not ahead: return
		body = ahead[0]
	if _has_failed: return
	for i in count:
		var before := body.global_position
		Input.action_press(_action(way))
		for tick in 150:
			await physics_frame
			if not is_instance_valid(body) or body.space != world.current_room or body.global_position.distance_to(before) > 3.0: break
		Input.action_release(_action(way))
		for tick in 240:
			await physics_frame
			if not is_instance_valid(body) or body.space != world.current_room or body.last_motion == Vector2.ZERO and not body.is_pushed() and body._nudge == Vector2.ZERO and not body.is_sinking(): break
		if not is_instance_valid(body) or body.space != world.current_room: return
		if body.global_position.distance_to(before) < 16.0:
			_check(false, "%s doesn't move" % body.name)
			return


func _take(id: int):
	var thing := _thing(id)
	_check(thing != null and thing.get_parent() == world.current_room, "it isn't in this room")
	if _has_failed: return
	if thing is Pickup: await _go(world.current_room.cell_at(thing.global_position))
	else:
		await _go_beside(thing)
		await _hold([&"grab"], 2)
		await _talk(0)
	await _wait(3)
	if is_instance_valid(thing): _check(thing.get("is_taken") == true, "it is still closed")
	var location: Dictionary = _dungeon.plan.locations.filter(func(other: Dictionary) -> bool: return int(other.id) == id)[0]
	var allowed := {}
	for way in _ways_to(location): for spell in way: allowed[spell] = true
	for spell in _used: _check(allowed.has(spell), "the plan doesn't say that %s needs %s. Take it before using that, or add it" % [location.name, spell])
	if _spells_of.has(location.get("home", "")): player.spellbook.learn(load(SPELLS % _spells_of[location.home]))


# Accepts everything that is said, and picks the option
func _talk(answer: int):
	var dialog: Dialog = current_scene.dialog
	for i in 40:
		await _wait(4)
		if dialog.is_open and dialog.visible: dialog._finish(answer if dialog._options else Dialog.NO_ANSWER)
		elif not dialog.is_open and i > 2: return


func _enter(entrance: Entrance):
	if not entrance: return
	var cell := world.current_room.cell_at(entrance.global_position)
	if entrance.way_in:
		await _go(cell)
		await _leave_room(Vector2i(entrance.way_in))
		return
	for way: Vector2i in WAYS.values():
		if _find_path(cell - way, -1).is_empty(): continue
		await _go(cell - way)
		await _leave_room(way)
		return
	_check(false, "there is no way to it")


# Walks on until another room is there
func _leave_room(way: Vector2i):
	var before := world.current_room
	Input.action_press(_action(way))
	for i in 150:
		await physics_frame
		if world.is_scrolling: break
	Input.action_release(_action(way))
	for i in 150:
		await physics_frame
		if not world.is_scrolling and world.current_room != before: break
	_check(world.current_room != before, "she is still in the room")
	await _wait(25)
	_calm()


# A spell that must not get her anywhere she couldn't walk back from. A fall is fine. Afterwards she is where she was
func _try_to_get_across(spell: String, way: Vector2i):
	var room := world.current_room
	var place := Vector3(player.global_position.x, player.global_position.y, player.elevation)
	var start := _cell()
	await _cast(spell, way, 120)
	if world.current_room == room: _check(_cell() == start or not _find_path(start, -1).is_empty(), "%s gets her across" % spell)
	world._put_player(place)
	await _wait(5)
	_calm()


# --- Walking ---


# Next to something, facing it. South of it if she can
func _go_beside(body: Body):
	if not body: return
	var cell := world.current_room.cell_at(body.global_position)
	for way: Vector2i in [Vector2i.UP, Vector2i.LEFT, Vector2i.RIGHT, Vector2i.DOWN]:
		if world.current_room.height_at(cell - way) != body.elevation or cell - way != _cell() and _find_path(cell - way, -1).is_empty(): continue
		await _go(cell - way)
		Input.action_press(_action(way))
		await _wait(6)
		Input.action_release(_action(way))
		player.facing = way
		await _wait(1)
		return
	_check(false, "there is no way to %s" % body.name)


# To a cell, and a height in levels if it has a bridge. Finds the way anew whenever something got in between
func _go(goal: Vector2i, level := -1):
	for tries in 6:
		if _has_failed: return
		if _cell() == goal and (level < 0 or _level() == level):
			await _walk_to(goal)
			return
		var path := _find_path(goal, level)
		_check(not path.is_empty(), "there is no way from level %s to %s. Solid near it: %s" % [player.elevation, goal, _solid_near(goal)])
		for i in path.size():
			var room := world.current_room
			if not await _walk_to(Vector2i(path[i].x, path[i].y)) or world.current_room != room: break
	_check(_cell() == goal, "she didn't arrive at %s" % goal)


# For messages
func _solid_near(cell: Vector2i) -> Array:
	return world.current_room.bodies.filter(func(body: Body) -> bool: return body.is_solid() and body != player and Vector2(world.current_room.cell_at(body.global_position) - cell).length() < 3.0).map(func(body: Body) -> String: return "%s %s %s %s" % [body.name, world.current_room.cell_at(body.global_position), body.elevation, world.current_room.cells_in(body.bounds())])


func _level() -> int:
	return roundi(player.elevation / Space.TILE)


func _walk_to(cell: Vector2i) -> bool:
	var goal := world.current_room.center_of(cell)
	for axis in [0, 1] if absf(goal.x - player.global_position.x) > absf(goal.y - player.global_position.y) else [1, 0]:
		var is_there := false
		for i in PATIENCE:
			var rest: float = goal[axis] - player.global_position[axis]
			if absf(rest) < 3.0:
				is_there = true
				break
			var way := Vector2i.ZERO
			way[axis] = int(signf(rest))
			Input.action_press(_action(way))
			await physics_frame
			Input.action_release(_action(way))
		if not is_there: return false
	for i in 40: # Jumping off a ledge
		if player.is_grounded: break
		await physics_frame
	return true


# Cells with levels, without the first. Empty when there is none
func _find_path(goal: Vector2i, level: int) -> Array[Vector3i]:
	var first := Vector3i(_cell().x, _cell().y, _level())
	var costs := {first: 0}
	var before := {}
	var waiting := [first]
	var solid := _solid_cells()
	while waiting:
		var best := 0
		for i in waiting.size(): if costs[waiting[i]] < costs[waiting[best]]: best = i
		var here: Vector3i = waiting.pop_at(best)
		if here.x == goal.x and here.y == goal.y and (level < 0 or here.z == level):
			var path: Array[Vector3i] = []
			while here != first:
				path.push_front(here)
				here = before[here]
			return path
		for way: Vector2i in WAYS.values():
			for next in _next_to(here, way):
				if solid.has(next): continue
				var cost: int = costs[here] + (1 if next.z >= here.z or world.current_room.ground_at(Vector2i(next.x, next.y)) == Space.Ground.STAIRS else DROP_COST)
				if cost >= costs.get(next, 1 << 30): continue
				if not costs.has(next): waiting.append(next)
				costs[next] = cost
				before[next] = here
	return []


func _next_to(here: Vector3i, way: Vector2i) -> Array[Vector3i]:
	var room := world.current_room
	var cell := Vector2i(here.x, here.y) + way
	var found: Array[Vector3i] = []
	if not room.has_cell(cell): return found
	var is_on_stairs := room.ground_at(Vector2i(here.x, here.y)) == Space.Ground.STAIRS and room.level_at(Vector2i(here.x, here.y)) == here.z
	var is_at_vines := way == Vector2i.UP and room.can_climb(cell) # Up the cliff ahead
	var highest := here.z + (1 if is_on_stairs and way == Vector2i.UP or is_at_vines else 0)
	var bridge := room.bridge_height(cell)
	if bridge != -INF and roundi(bridge / Space.TILE) <= highest: found.append(Vector3i(cell.x, cell.y, roundi(bridge / Space.TILE)))
	var can_swim := player.is_sea_dragon() and room.ground_at(cell) == Space.Ground.WATER
	if room.ground_at(cell) not in FLOORS and not can_swim: return found
	var level := room.level_at(cell)
	if level <= highest and (found.is_empty() or found[0].z != level) and not (not found.is_empty() and found[0].z == here.z): found.append(Vector3i(cell.x, cell.y, level))
	return found


# Where something stands in the way. On top of low things she could stand, but nobody plans with that
func _solid_cells() -> Dictionary:
	var cells := {}
	var room := world.current_room
	for body in room.bodies:
		var is_way_down: bool = body is Entrance and body.way_in == Vector2.ZERO
		if body == player or not body.is_solid() and not is_way_down: continue
		var level := roundi(body.elevation / Space.TILE)
		for cell in room.cells_in(body.bounds()):
			for z in range(level, roundi((body.top()) / Space.TILE) + (0 if body.tallness >= Space.TILE else 1)): cells[Vector3i(cell.x, cell.y, z)] = true
	return cells


func _settle():
	await process_frame
	await process_frame
	await _wait(5)
