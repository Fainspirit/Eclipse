class_name RoomBlueprint extends RefCounted

# BOTH: used for random worlds and for drawn ones.
#
# What a room consists of, as plain grids and a list of bodies. Can be filled by drawings: rows
# of text with a symbol per cell, which data/symbols.json explains. Makes as many equal rooms as
# needed

const SYMBOLS = "res://world/generator/data/symbols.json"
const SCENE_FOLDERS = ["res://objects", "res://enemies", "res://people"]
const NOTHING = " " # Leaves the cell as it is

static var _symbols: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(SYMBOLS))

var name := ""
var position := Vector2.ZERO # Pixels, in the world
var size: Vector2i # Cells
var art: Texture2D
var trees: Texture2D # Null for walls of rock
var is_dark := false
var is_outside := false # Its land blends into those beside it
var lands: Dictionary[Vector2i, LandLook] = {} # Cells that look like the land beside it
var is_cold := false
var below := "" # As in Room
var below_offset := Vector2i.ZERO
var area := "" # As in Room
var prints := &"" # As in Room
var land := "" # As in Room
var map_name := "" # As in Room
var music := "field" # As in Room
var ground: Dictionary[Vector2i, Space.Ground] = {}
var levels: Dictionary[Vector2i, int] = {}
var bridges: Dictionary[Vector2i, int] = {} # Their levels
var looks: Dictionary[Vector2i, GroundVisual.Look] = {}
var bodies: Array[BodyPlan] = []
var lock_at: Dictionary[Vector2i, String] = {} # Which obstacle a cell is part of. For checks
var taken: Dictionary[Vector2i, bool] = {} # Cells with a body

var _counts: Dictionary[String, int] = {} # Bodies of each scene, for their names


func _init(room_size: Vector2i) -> void:
	size = room_size


func fill(area: Rect2i, kind: Space.Ground):
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x): ground[Vector2i(x, y)] = kind


# Draws rows of symbols. Triggers in a drawing open its gates. What it leaves
# plain gets the looks given
func draw(rows: Array, corner: Vector2i, obstacle := "", wall_look := GroundVisual.Look.NATURAL, floor_look := GroundVisual.Look.NATURAL):
	var first := bodies.size()
	for y in rows.size():
		for x in rows[y].length():
			if rows[y][x] == NOTHING: continue
			var cell := corner + Vector2i(x, y)
			var symbol: Dictionary = _symbols[rows[y][x]]
			ground[cell] = Space.Ground[symbol.get("ground", "FLOOR")]
			if symbol.has("level"): levels[cell] = int(symbol.level)
			else: levels.erase(cell)
			if symbol.has("bridge"): bridges[cell] = int(symbol.bridge)
			else: bridges.erase(cell)
			var look := GroundVisual.Look.NATURAL
			if symbol.has("look"): look = GroundVisual.Look[symbol.look]
			elif ground[cell] == Space.Ground.WALL: look = wall_look
			elif ground[cell] == Space.Ground.FLOOR: look = floor_look
			if look != GroundVisual.Look.NATURAL: looks[cell] = look
			else: looks.erase(cell)
			if obstacle: lock_at[cell] = obstacle
			for body in symbol.get("bodies", []): add_body(body.scene, cell, body.get("with", {}))
	var drawn := bodies.slice(first)
	for body in drawn: if body.properties.has("stays_open"): body.opened_by.assign(drawn.filter(func(other: BodyPlan) -> bool: return other.scene in ["placeholder_torch", "placeholder_machine", "placeholder_pressure_plate"]))


# Lifts what was drawn, or its bridges, by rows of digits. Other symbols leave the height alone
func lift(rows: Array, corner: Vector2i):
	for y in rows.size():
		for x in rows[y].length():
			if not rows[y][x].is_valid_int(): continue
			var cell := corner + Vector2i(x, y)
			if bridges.has(cell): bridges[cell] = int(rows[y][x])
			else: levels[cell] = int(rows[y][x])


# Gives it a name of its own unless it has one
func add_body(scene: String, cell: Vector2i, properties := {}, body_name := "") -> BodyPlan:
	_counts[scene] = _counts.get(scene, 0) + 1
	var body := BodyPlan.new()
	body.scene = scene
	body.cell = cell
	body.properties = properties
	body.name = body_name if body_name else "%s%d" % [scene.trim_prefix("placeholder_").to_pascal_case(), _counts[scene]]
	bodies.append(body)
	taken[cell] = true
	return body


# Whether nothing but flat floor is there
func is_plain(area: Rect2i) -> bool:
	for y in range(area.position.y, area.end.y):
		for x in range(area.position.x, area.end.x):
			var cell := Vector2i(x, y)
			if ground.get(cell, Space.Ground.WALL) != Space.Ground.FLOOR or levels.has(cell) or taken.has(cell): return false
	return true


# Pixels, in the world
func bounds() -> Rect2:
	return Rect2(position, Vector2(size * Space.TILE))


# Names of other rooms with bodies that its own are linked to
func tied_rooms() -> Array[StringName]:
	var names: Array[StringName] = []
	for plan in bodies:
		for others: Variant in plan.links.values():
			if others is String: continue
			for other: String in others: if other.contains("/") and StringName(other.get_slice("/", 0)) not in names: names.append(StringName(other.get_slice("/", 0)))
	return names


func has_quest() -> bool:
	return bodies.any(func(plan: BodyPlan) -> bool: return plan.properties.has("quest"))


# Where its doors are, in pixels of the world, but those that only show once something is done
func doors() -> PackedVector2Array:
	var hidden := []
	for plan in bodies: hidden.append_array(plan.links.get("shows", []))
	var places: PackedVector2Array = []
	for plan in bodies: if plan.properties.has("leads_to") and plan.name not in hidden: places.append(position + (Vector2(plan.cell) + Vector2(0.5, 0.5)) * Space.TILE)
	return places


# Not in the tree yet
func to_room() -> BuiltRoom:
	var room := to_empty_room()
	for plan in bodies:
		var body: Body = _scene_of(plan.scene).instantiate()
		body.name = plan.name
		body.position = (Vector2(plan.cell) + Vector2(0.5, 0.5)) * Space.TILE
		for property: String in plan.properties: _set_property(body, property, plan.properties[property])
		room.add_child(body)
	for plan in bodies: if plan.guarded_by: room.get_node(NodePath(plan.name)).set(&"guard", room.get_node(NodePath(plan.guarded_by.name)))
	for plan in bodies:
		if not plan.opened_by: continue
		var triggers: Array[Trigger] = []
		for trigger in plan.opened_by: triggers.append(room.get_node(NodePath(trigger.name)))
		(room.get_node(NodePath(plan.name)) as Gate).triggers = triggers
	for plan in bodies: _link(room, plan)
	return room


# Only its ground, without anything in it
func to_empty_room() -> BuiltRoom:
	var room := BuiltRoom.new()
	room.blueprint = self
	room.name = name
	room.position = position
	room.size = Vector2(size * Space.TILE)
	room.art = art
	room.trees = trees
	room.is_dark = is_dark
	room.is_cold = is_cold
	room.area = area
	room.land = land
	room.prints = prints
	room.map_name = map_name
	room.music = music
	room.below = below
	room.below_offset = below_offset
	return room


# Lists of numbers become cells or places. Rewards are written by what they give
func _set_property(body: Body, property: String, value: Variant):
	match typeof(body.get(property)):
		TYPE_VECTOR2I: value = Vector2i(int(value[0]), int(value[1])) if value is Array else value
		TYPE_VECTOR2: value = Vector2(value[0], value[1]) if value is Array else value
		TYPE_PACKED_VECTOR2_ARRAY: value = PackedVector2Array(value.map(func(pair: Array) -> Vector2: return Vector2(pair[0], pair[1])))
	if property == "reward" and value is Dictionary:
		var reward := Reward.new()
		for part: String in value: reward.set(part, value[part])
		value = reward
	body.set(property, value)


# Ties bodies of this room to each other. Those in other rooms come later, from BuiltRoom
func _link(room: Room, plan: BodyPlan):
	var body := room.get_node(NodePath(plan.name))
	for property: String in plan.links:
		var names: Variant = plan.links[property]
		if names is String: body.set(property, room.get_node(NodePath(names)))
		else: for other: String in names: if not other.contains("/"): body.get(property).append(room.get_node(NodePath(other)))


func _scene_of(scene: String) -> PackedScene:
	for folder: String in SCENE_FOLDERS:
		var path := folder.path_join(scene + ".tscn")
		if ResourceLoader.exists(path): return load(path)
	assert(false, "there is no scene " + scene)
	return null


class BodyPlan:
	var name: String
	var scene: String
	var cell: Vector2i
	var properties: Dictionary
	var guarded_by: BodyPlan # An enemy, for something that holds a reward
	var opened_by: Array[BodyPlan] = [] # Triggers, for a gate
	var links := {} # Property to a name or a list of names of bodies. "Room/Name" for ones elsewhere
