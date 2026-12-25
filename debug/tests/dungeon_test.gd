extends TestCase

# STATIC generation: a test of the drawn dungeons.
#
# Plays every dungeon of the drawn maps as its file says in `solution`, with real walking, pushing and spells. Also checks its
# `areas`: that no choice of doors to spend keys on ever locks her out of what the plan says she can get. Options after `--`:
# --dungeon=<file name part>, --seed=<number> for other chances (they should all work), --log prints every step, --shots=<folder> takes pictures of all rooms and at `shot` steps, and --pictures
# stops after those of the rooms (tools/maps/room_pictures.py puts them together).
# The steps are explained in maps/CLAUDE.md

const MAIN = "res://main/main.tscn"
const SPELLS = "res://spells/data/%s.tres"
const WAYS: Dictionary[String, Vector2i] = {"up": Vector2i.UP, "down": Vector2i.DOWN, "left": Vector2i.LEFT, "right": Vector2i.RIGHT}
const PATIENCE = 90 # Ticks to walk one cell
const DROP_COST = 30 # Steps she rather walks than jump off a ledge
const FLOORS = [Space.Ground.FLOOR, Space.Ground.PUDDLE, Space.Ground.ICE, Space.Ground.WEAK, Space.Ground.STAIRS]
const KEYS = ["small", "big"]
const FIGHT_SECONDS = 90 # Of game time, for a boss
const EDGE = 48.0 # Pixels she stays from the sides of the room in a fight
const REACTION_TICKS = 12 # Before she answers what an enemy just began, like a person

var world: World
var _wanted := ""
var _is_logging := false
var _is_only_looking := false
var _spells_of := {} # By item name
var _generator := WorldGenerator.new()
var _dungeon: Dictionary
var _used := {} # Spells cast so far
var _used_before := {} # Those cast when she first came to a room
var _where := "" # The step, for messages
var _has_failed := false
var _hits_taken := 0
var _seed := 1 # Of what enemies decide by chance


func _initialize() -> void:
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--dungeon="): _wanted = argument.trim_prefix("--dungeon=")
		if argument.begins_with("--seed="): _seed = argument.trim_prefix("--seed=").to_int()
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
	_used_before.clear()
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
	seed(_seed)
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
	if not _used_before.has(world.current_room.name): _used_before[world.current_room.name] = _used.duplicate()
	match words[0]:
		"go": await _go(Vector2i(words[1].to_int(), words[2].to_int()), words[3].to_int() if words.size() > 3 else -1)
		"travel":
			var room := world.get_node_or_null(words[1]) as Room
			_check(room != null, "there is no such room")
			if room: world._put_player(Vector3(room.position.x + (words[2].to_int() + 0.5) * Space.TILE, room.position.y + (words[3].to_int() + 0.5) * Space.TILE, room.level_at(Vector2i(words[2].to_int(), words[3].to_int())) * Space.TILE))
			await _wait(3)
			_calm()
		"knows": _check(player.journal.fits([words[1]]), "she doesn't" if not words[1].begins_with("!") else "she knows it already")
		"walk": # Straight there, over what the path finder can't know, such as blocks that only light shows
			var room := world.current_room
			var goal := Vector2i(words[1].to_int(), words[2].to_int())
			for i in 6: if await _walk_to(goal) or world.current_room != room: break # Far walks take several
			_check(_cell() == goal and world.current_room == room, "she didn't walk there")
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
		"afresh": _used = _used_before[world.current_room.name].duplicate() # Back at a fork: other branches need nothing of this one
		"until": # As expect, or with `at x y` as that, but gives it up to ten seconds, such as for what goes to and fro
			for i in 600:
				var body := _find(words[1])
				if not body or (_state_of(words[1]) == words[2] if words[2] != "at" else body.global_position.distance_to(world.current_room.center_of(Vector2i(words[3].to_int(), words[4].to_int()))) < 8.0): break
				await _wait(1)
				if i == 599: _check(false, "it never is")
		"defeat":
			for body in world.current_room.get_children(): if body is Enemy and (words[1] == "all" or body.name == words[1]): body.health.damage(999)
			await _wait(10)
		"at": # Where something that moved has got to, give or take a cell
			var thing := _find(words[1])
			var cell := world.current_room.cell_at(thing.global_position) if thing else Vector2i.ZERO
			_check(thing != null and maxi(absi(cell.x - words[2].to_int()), absi(cell.y - words[3].to_int())) <= 1, "%s is at %s" % [words[1], cell])
		"fight": await _fight(words[1], words[2] if words.size() > 2 else "")
		"learn": player.spellbook.learn(load(SPELLS % words[1])) # One from elsewhere, for what needs it
		"wake": _find(words[1]).process_mode = Node.PROCESS_MODE_INHERIT
		"expect": _check(_state_of(words[1]) == words[2], "%s is %s" % [words[1], _state_of(words[1])])
		"flows": # What runs through a channel piece: water, energy or none
			var piece := _find(words[1]) as ChannelPiece
			var flow := "not a channel" if not piece else piece.holds.name if piece.holds else "none"
			_check(flow == words[2], "%s holds %s" % [words[1], flow])
		"faces": # Which sides a channel piece joins now, in the order n e s w
			var piece := _find(words[1]) as ChannelPiece
			var joined := ""
			for i in 4: if piece and piece.mask() & (1 << i): joined += ChannelPiece.SIDES[i]
			_check(joined == words[2], "%s joins %s" % [words[1], joined])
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
			var others := body.space.bodies.filter(func(other: Body) -> bool: return other != body and other != player and other.global_position.distance_to(body.global_position) < 80.0)
			_check(false, "%s doesn't move from %s, beside %s" % [body.name, world.current_room.cell_at(body.global_position), others.map(func(other: Body) -> String: return other.name)])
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


# --- Fighting ---


# Plays against an enemy with the buttons until it is gone: stays out of the way while it attacks, casts when the spell
# would do something, and uses the sword where it can. Asks only what any enemy can tell, and notices what it does a
# moment late. She can be hit meanwhile; her health is refilled and the hits are counted
func _fight(enemy_name: String, spell_name: String):
	var enemy := _find(enemy_name) as Enemy
	if not enemy: return
	var spell: Spell = load(SPELLS % spell_name) if spell_name else null
	if spell:
		_check(spell in player.spellbook.known, "she doesn't know " + spell_name)
		if _has_failed: return
		player.spellbook.equip(0, spell)
	var room := world.current_room
	var start := world._place_of_player()
	var times_out := 0 # Knocked or walked out of the room
	var count := func(_attack: AttackData, _away: Vector2, _element: Element.Kind): _hits_taken += 1
	_hits_taken = 0
	player.hurtbox.process_mode = Node.PROCESS_MODE_INHERIT
	player.hurtbox.hit.connect(count)
	enemy.process_mode = Node.PROCESS_MODE_INHERIT
	var shots := {} # Where each was last tick
	var seen := [] # What it did in the last ticks: buried, attacking, able to act
	var casts := 0
	var was_casting := false
	seed(_seed) # The same fight every run
	var swings := 0
	var ticks := 0
	while ticks < FIGHT_SECONDS * 60 and is_instance_valid(enemy) and not enemy.is_queued_for_deletion():
		if world.current_room != room and not world.is_scrolling: # Back in, as she would go
			times_out += 1
			world._put_player(start)
			enemy.process_mode = Node.PROCESS_MODE_INHERIT
			await _wait(30)
			continue
		seen.append([enemy.is_buried, enemy.pose != &"" or not enemy.is_grounded and enemy.flight_height == 0.0, enemy.can_act()])
		if seen.size() > REACTION_TICKS: seen.pop_front()
		var threats := _threats(room, shots)
		var pressed := _decide_fight(enemy, spell, seen[0], threats)
		# A button that acts is held for two ticks and let go for one, or the game misses the press
		var is_button := [&"spell_1", &"attack", &"roll"].any(func(action: StringName) -> bool: return action in pressed)
		for action: StringName in pressed: Input.action_press(action)
		await _wait(2 if is_button else 1)
		for action: StringName in pressed: Input.action_release(action)
		if is_button: await _wait(1)
		ticks += 3 if is_button else 1
		casts += int(player.is_casting and not was_casting)
		was_casting = player.is_casting
		swings += int(&"attack" in pressed)
		player.health.heal(99)
	if spell and casts > 0: _used[spell_name] = true
	player.hurtbox.hit.disconnect(count)
	player.hurtbox.process_mode = Node.PROCESS_MODE_DISABLED
	var is_beaten := not is_instance_valid(enemy) or enemy.is_queued_for_deletion()
	print("fight %s: %s after %.1f s, %d casts, %d swings, %d hits taken, %d times out of the room" % [enemy_name, "won" if is_beaten else "not won", ticks / 60.0, casts, swings, _hits_taken, times_out])
	_check(is_beaten, "%s is still there, with %s health" % [enemy_name, enemy.health.current if is_instance_valid(enemy) else 0])
	await _wait(30)


# Shots in the air: place and velocity
func _threats(room: Room, last: Dictionary) -> Array:
	var found := []
	for child in room.get_children():
		if child is not EnemyShot: continue
		var point: Vector2 = child.global_position - Vector2(0, child._elevation + 1.0)
		if last.has(child): found.append([point, (point - last[child]) * 60.0])
		last[child] = point
	return found


# The buttons for this tick
func _decide_fight(enemy: Enemy, spell: Spell, noticed: Array, shots: Array) -> Array[StringName]:
	var room := world.current_room
	var here := player.global_position
	var there := enemy.global_position
	var is_buried: bool = noticed[0] and enemy.is_buried
	var is_attacking: bool = noticed[1]
	var is_helpless: bool = not noticed[2] and not noticed[0] and not enemy.can_act()
	var can_pay := spell != null and spell.cost_now(player.spellbook, player) <= player.mana.current
	if player.is_casting or player.weapon.is_swinging() or not player.can_act(): return []
	# Under the ground: a spell that reaches the ground ahead, from in line with it
	if enemy.is_buried:
		if not is_buried or not can_pay or spell.aim != Spell.Aim.AHEAD: return _walk_fight(there, 96.0, enemy, shots)
		var under := room.cell_at(there)
		var mine := _cell()
		for way: Vector2i in WAYS.values():
			for distance in range(1, ceili(spell.reach / Space.TILE) + 1):
				if mine + way * distance == under: return _face_and(way, &"spell_1")
		var best := Vector2.INF
		for way: Vector2i in WAYS.values():
			for distance: int in [1, 2, 3]:
				var cell: Vector2i = under - way * distance
				var place := room.center_of(cell)
				if _is_free(place) and here.distance_to(place) < here.distance_to(best): best = place
		return _walk_fight(best if best != Vector2.INF else there, 0.0, enemy, shots)
	var offset := there - here
	var way := Vector2i(int(signf(offset.x)), 0) if absf(offset.x) > absf(offset.y) else Vector2i(0, int(signf(offset.y)))
	var along := absf(offset.x) if way.x else absf(offset.y)
	var aside := absf(offset.y) if way.x else absf(offset.x)
	var wide := (enemy.footprint.y if way.x else enemy.footprint.x) / 2.0
	var deep := (enemy.footprint.x if way.x else enemy.footprint.y) / 2.0
	var is_seen := not enemy.is_hidden and enemy.can_be_targeted
	var can_cut := is_seen and (enemy.is_grounded or enemy.flight_height > 0.0 and not enemy.is_aloft()) and not (enemy.is_armored and enemy.can_act())
	var would_burn: bool = spell != null and spell.element != Element.Kind.NONE and spell.element in enemy.hurt_by or spell != null and enemy.is_aloft() # Or brings it down
	var safe := is_helpless or not is_attacking
	if safe and can_cut and along < deep + 42.0 and aside < wide + 8.0: return _face_and(way, &"attack")
	if is_seen and can_pay and would_burn and along < spell.reach and aside < wide and along > 72.0: return _face_and(way, &"spell_1")
	if is_attacking and not is_helpless: return _walk_fight(there, 144.0, enemy, shots)
	if can_cut and (is_helpless or not would_burn or not can_pay):
		var spot := there - Vector2(way) * (deep + 26.0)
		return _walk_fight(spot, 0.0, enemy, shots)
	if would_burn and can_pay: # In line with it, a few tiles off
		var spot := there - Vector2(way) * 112.0
		return _walk_fight(spot, 0.0, enemy, shots)
	return _walk_fight(there, 80.0, enemy, shots)


func _face_and(way: Vector2i, button: StringName) -> Array[StringName]:
	if player.facing == Vector2(way): return [button]
	return [_action(way)]


func _is_free(point: Vector2) -> bool:
	var room := world.current_room
	var area := Rect2(point - player.footprint / 2.0, player.footprint)
	var inner := room.bounds().grow(-EDGE) # Not out of the room and away from the fight
	if not inner.has_point(point) and point.distance_to(inner.get_center()) >= player.global_position.distance_to(inner.get_center()): return false
	for cell in room.cells_in(area):
		if not room.has_cell(cell) or room.ground_at(cell) not in FLOORS or absf(room.height_at(cell) - player.elevation) > Space.STEP: return false
	return not room.is_blocked(player, area, player.elevation)


# Towards a point, keeping a distance to it, around walls, the enemy and shots. Rolls when one is about to hit
func _walk_fight(goal: Vector2, distance: float, enemy: Enemy, shots: Array) -> Array[StringName]:
	var here := player.global_position
	var best := Vector2i.ZERO
	var best_cost := INF
	var is_in_danger := false
	for x: int in [0, -1, 1]:
		for y: int in [0, -1, 1]:
			var way := Vector2(x, y).normalized()
			var place := here + way * clampf(absf(here.distance_to(goal) - distance), 4.0, 32.0)
			if way and (not _is_free(here + way * 12.0) or not _is_free(place)): continue
			var cost := absf(place.distance_to(goal) - distance)
			if not enemy.is_buried and not enemy.is_hidden and enemy.can_act() and place.distance_to(enemy.global_position) < 56.0: cost += (56.0 - place.distance_to(enemy.global_position)) * 6.0
			if distance > 0.0 and way and not _is_free(here + way * 80.0): cost += 48.0 # Not into a corner
			for shot: Array in shots:
				for step in range(1, 9):
					var moment := step * 0.05
					var gap: float = (here + way * player.speed * moment).distance_to(shot[0] + shot[1] * moment)
					if gap < 26.0:
						cost += 400.0 - step * 30.0
						if way == Vector2.ZERO and step <= 4: is_in_danger = true
						break
			if cost < best_cost:
				best_cost = cost
				best = Vector2i(x, y)
	var pressed: Array[StringName] = []
	if best.x: pressed.append(_action(Vector2i(best.x, 0)))
	if best.y: pressed.append(_action(Vector2i(0, best.y)))
	if goal.distance_to(here) < 4.0 and distance == 0.0 and shots.is_empty(): pressed.clear()
	if is_in_danger and pressed and player.can_roll(): pressed.append(&"roll")
	return pressed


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
