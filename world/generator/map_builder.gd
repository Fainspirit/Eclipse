class_name MapBuilder extends WorldBuilder

# Makes the rooms of a world with a drawn map, which its plan names under `map`. The map is a file
# in maps/: rooms of any size, placed in cells, each with its own biome, a drawing with a symbol per
# cell, and what stands in it. The plan alone says what has to be passed to get where; tests
# compare the two

const MAPS = "res://world/generator/maps"

var _map: Dictionary


# Returns whether there is such a map, with a place for every location
func build(plan: Dictionary) -> bool:
	_map = read_map(plan.map)
	if not _map: return false
	_read_scenes()
	var locations := {}
	for location: Dictionary in plan.locations: locations[str(int(location.id))] = location
	for drawn: Dictionary in _map.rooms:
		var room := _read_room(drawn)
		for id: String in drawn.get("locations", {}): if locations.has(id): _add_location(room, locations[id], _cell(drawn.locations[id]), drawn.get("location_details", {}).get(id, {}))
		for id: String in drawn.get("guardians", {}): _add_guardian(room, int(id), drawn.guardians[id].scene, _cell(drawn.guardians[id].at))
		rooms.append(room)
	start = (Vector2(_cell(_map.start)) + Vector2(0.5, 0.5)) * Space.TILE
	return places.size() == locations.size()


# Of the map, so saves know when it was changed
func version() -> int:
	return int(_map.version)


# Empty without such a map
static func read_map(map_name: String) -> Dictionary:
	var file := MAPS.path_join(map_name.validate_filename() + ".json")
	return SaveFile.read(file) if FileAccess.file_exists(file) else {}


func _read_room(drawn: Dictionary) -> RoomBlueprint:
	var rows: Array = drawn.rows
	var room := RoomBlueprint.new(Vector2i(rows[0].length(), rows.size()))
	room.name = drawn.name
	room.position = Vector2(_cell(drawn.at) * Space.TILE)
	_dress(room, _biomes[drawn.biome], drawn.get("has_trees", true))
	room.area = drawn.get("area", drawn.biome)
	room.is_dark = drawn.get("is_dark", room.is_dark)
	room.draw(rows, Vector2i.ZERO)
	room.lift(drawn.get("heights", []), Vector2i.ZERO)
	for lock: Dictionary in drawn.get("locks", []): room.draw(_locks[lock.obstacle], _cell(lock.at), lock.obstacle, GroundVisual.Look[lock.get("look", "NATURAL")], GroundVisual.Look[lock.get("floor", "NATURAL")])
	for body: Dictionary in drawn.get("bodies", []): room.add_body(body.scene, _cell(body.at), body.get("with", {}))
	for entrance: String in drawn.get("entrances", {}): _add_entrance(room, entrance, drawn.entrances[entrance])
	return room


func _add_entrance(room: RoomBlueprint, entrance: String, drawn: Dictionary):
	room.add_body(drawn.scene, _cell(drawn.at), {"leads_to": drawn.to}, entrance)


func _cell(numbers: Array) -> Vector2i:
	return Vector2i(int(numbers[0]), int(numbers[1]))
