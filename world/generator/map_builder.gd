class_name MapBuilder extends WorldBuilder

# STATIC generation: reads the drawn dungeons and maps, with nothing left to chance.
#
# Makes the rooms of a world with a drawn map, which its plan names under `map`. The map is a file
# in maps/: rooms of any size, placed in cells, each with its own biome, a drawing with a symbol per
# cell, and what stands in it. The plan alone says what has to be passed to get where; tests
# compare the two

const MAPS = "res://world/generator/maps"

const LEVELS_BEHIND = {"placeholder_cave_mouth": 2, "placeholder_house_door": 2, "placeholder_gateway": 2} # How much land has to rise behind a door for all of it to fit
const BEHIND_DOORS: Array[Vector2i] = [Vector2i(-1, -1), Vector2i(0, -1), Vector2i(1, -1), Vector2i(-1, -2), Vector2i(0, -2), Vector2i(1, -2)]

var _map: Dictionary


# Returns whether there is such a map, with a place for every location
func build(plan: Dictionary) -> bool:
	_map = read_map(plan.map)
	if not _map: return false
	_read_scenes()
	start = (Vector2(_cell(_map.start)) + Vector2(0.5, 0.5)) * Space.TILE
	return _read_rooms(plan.locations)


# One dungeon alone with the rooms of the world it adds to, and what those are tied to, for tests
func build_dungeon(dungeon: Dictionary) -> bool:
	_read_scenes()
	_map = read_map(dungeon.map)
	var rooms := {}
	for room: Dictionary in _map.rooms: rooms[room.name] = room
	var names: Array = rooms.keys().filter(func(room: String) -> bool: return rooms[room].get("dungeon", "") == dungeon.name or dungeon.get("adds", {}).has(room))
	for at_name: String in names: # Grows meanwhile
		for other in _tied_to(rooms[at_name]): if other not in names: names.append(other)
	_map.rooms = _map.rooms.filter(func(room: Dictionary) -> bool: return room.name in names)
	var corner := _cell(dungeon.at)
	for room: Dictionary in _map.rooms: if room.name == dungeon.get("start_room", ""): corner = _cell(room.at)
	start = (Vector2(corner + _cell(dungeon.start)) + Vector2(0.5, 0.5)) * Space.TILE
	return _read_rooms(dungeon.plan.locations + _other_locations(dungeon))


# Names of the rooms that its bodies have links to
func _tied_to(room: Dictionary) -> Array[String]:
	var names: Array[String] = []
	for body: Dictionary in room.get("bodies", []):
		for others: Variant in body.get("links", {}).values():
			if others is Array: for other: String in others: if other.contains("/"): names.append(other.get_slice("/", 0))
	return names


# What already lies in the other rooms, so the test has the people there as the game does
func _other_locations(dungeon: Dictionary) -> Array:
	var own: Array = dungeon.plan.locations.map(func(location: Dictionary) -> int: return int(location.id))
	var there := []
	for room: Dictionary in _map.rooms: if room.get("dungeon", "") != dungeon.name: there.append_array(room.get("locations", {}).keys())
	var world := SaveFile.read(WorldRun.PREMADE_FOLDER.path_join(dungeon.map + ".json"))
	return world.get("locations", []).filter(func(location: Dictionary) -> bool: return str(int(location.id)) in there and int(location.id) not in own)


func _read_rooms(planned: Array) -> bool:
	var locations := {}
	for location: Dictionary in planned: locations[str(int(location.id))] = location
	for drawn: Dictionary in _map.rooms:
		var room := _read_room(drawn)
		for id: String in drawn.get("locations", {}): if locations.has(id): _add_location(room, locations[id], _cell(drawn.locations[id]), drawn.get("location_details", {}).get(id, {}))
		if room.trees: for id: String in drawn.get("locations", {}): if not locations.has(id): room.add_body(BUSH, _cell(drawn.locations[id])) # Where a chest was taken out of the world
		for id: String in drawn.get("guardians", {}): _add_guardian(room, int(id), drawn.guardians[id].scene, _cell(drawn.guardians[id].at), drawn.guardians[id].get("with", {}))
		rooms.append(room)
	LandBlender.blend(rooms)
	return places.size() == locations.size()


# Of the map, so saves know when it was changed
func version() -> int:
	return int(_map.version)


# Empty without such a map. Its dungeons come from the folder of the same name, one file each, with the corner that
# their rooms are placed from
static func read_map(map_name: String) -> Dictionary:
	var file := MAPS.path_join(map_name.validate_filename() + ".json")
	if not FileAccess.file_exists(file): return {}
	var map := SaveFile.read(file)
	var dungeons := Array(dungeon_files(map_name)).map(read_dungeon)
	for dungeon: Dictionary in dungeons: map.rooms.append_array(dungeon.rooms)
	for dungeon: Dictionary in dungeons:
		for room: Dictionary in map.rooms: if dungeon.get("adds", {}).has(room.name): _add_to(room, dungeon.adds[room.name])
	return map


# What a dungeon or quest puts into a room of the world or of another dungeon: bodies, entrances and so on, and `patches` of its ground, where
# spaces leave it as it is
static func _add_to(room: Dictionary, more: Dictionary):
	for key: String in more:
		if key == "patches": for patch: Dictionary in more.patches: _patch(room, patch)
		elif more[key] is Array: room.get_or_add(key, []).append_array(more[key])
		elif more[key] is Dictionary: room.get_or_add(key, {}).merge(more[key], true)
		else: room[key] = more[key]


static func _patch(room: Dictionary, patch: Dictionary):
	for key: String in ["rows", "heights"]:
		if not patch.has(key): continue
		var lines: Array = room.get_or_add(key, [])
		while lines.size() < room.rows.size(): lines.append("")
		for y in patch[key].size():
			var line: String = lines[patch.at[1] + y].rpad(room.rows[0].length())
			for x in patch[key][y].length(): if patch[key][y][x] != " ": line[patch.at[0] + x] = patch[key][y][x]
			lines[patch.at[1] + y] = line


static func dungeon_files(map_name: String) -> PackedStringArray:
	var folder := MAPS.path_join(map_name.validate_filename())
	var files: PackedStringArray
	if DirAccess.dir_exists_absolute(folder):
		for file in DirAccess.get_files_at(folder): if file.get_extension() == "json": files.append(folder.path_join(file))
	return files


static func read_dungeon(file: String) -> Dictionary:
	var dungeon := SaveFile.read(file)
	dungeon.map = file.get_base_dir().get_file()
	for room: Dictionary in dungeon.rooms:
		room.at = [room.at[0] + dungeon.at[0], room.at[1] + dungeon.at[1]]
		room.area = room.get("area", dungeon.name)
		room.biome = room.get("biome", dungeon.biome)
		room.has_trees = false
		room.dungeon = dungeon.name
	return dungeon


func _read_room(drawn: Dictionary) -> RoomBlueprint:
	var rows: Array = drawn.rows
	var room := RoomBlueprint.new(Vector2i(rows[0].length(), rows.size()))
	room.name = drawn.name
	room.position = Vector2(_cell(drawn.at) * Space.TILE)
	_dress(room, _biomes[drawn.biome], drawn.get("has_trees", true))
	room.is_outside = drawn.get("has_trees", true) and not drawn.has("dungeon")
	room.area = drawn.get("area", drawn.biome)
	room.map_name = drawn.get("dungeon", "")
	if not drawn.has("dungeon"): room.land = drawn.name # One of many rooms in a large area
	room.is_dark = drawn.get("is_dark", room.is_dark)
	room.is_cold = drawn.get("is_cold", false)
	room.draw(rows, Vector2i.ZERO)
	for lock: Dictionary in drawn.get("locks", []): room.draw(lock.get("rows", _locks[lock.obstacle]), _cell(lock.at), lock.obstacle, GroundVisual.Look[lock.get("look", "NATURAL")], GroundVisual.Look[lock.get("floor", "NATURAL")])
	room.lift(drawn.get("heights", []), Vector2i.ZERO) # Also what locks were drawn over
	for body: Dictionary in drawn.get("bodies", []): room.add_body(body.scene, _cell(body.at), body.get("with", {}), body.get("name", "")).links = body.get("links", {})
	room.below = drawn.get("below", "")
	room.below_offset = _cell(drawn.get("below_offset", [0, 0]))
	for entrance: String in drawn.get("entrances", {}): _add_entrance(room, entrance, drawn.entrances[entrance])
	return room


func _add_entrance(room: RoomBlueprint, entrance: String, drawn: Dictionary):
	var cell := _cell(drawn.at)
	room.add_body(drawn.scene, cell, {"leads_to": drawn.to}, entrance)
	if drawn.scene in LEVELS_BEHIND: _raise_behind(room, cell, room.levels.get(cell, 0) + int(LEVELS_BEHIND[drawn.scene]))


# So a doorway isn't taller than what it is in. Leaves alone what already is high enough, or isn't plain land or wall
func _raise_behind(room: RoomBlueprint, door: Vector2i, level: int):
	for place in BEHIND_DOORS:
		var cell := door + place
		if room.ground.get(cell, -1) == Space.Ground.WALL: room.levels[cell] = maxi(room.levels.get(cell, 0), room.levels.get(door, 0))
		elif room.ground.get(cell, -1) == Space.Ground.FLOOR and not room.taken.has(cell) and not room.bridges.has(cell): room.levels[cell] = maxi(room.levels.get(cell, 0), level)


func _cell(numbers: Array) -> Vector2i:
	return Vector2i(int(numbers[0]), int(numbers[1]))
