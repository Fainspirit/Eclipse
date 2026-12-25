class_name Room extends Space

# One screen or more of the world, with its origin at the top left. Reads its ground from tile
# layers, which are only for editing; a GroundVisual draws it. Child bodies live in it

signal dropped(body: Body, cell: Vector2i) # Through a pit, to the room below

const DROP_HEIGHT = 96.0 # Pixels above the floor where what fell from above appears
const GROUND_DATA = "ground" # TileSet custom data: a Space.Ground
const SPLASH = preload("res://assets/art/splash.png")
const SPLASH_DEPTH = 15.0 # Pixels below a body, to where the water covers it
const SPLASH_MIDDLE = 0.667 # Of its rings, down the picture
const LEVEL_DATA = "level" # TileSet custom data, for the height and bridge layers

@export var ground_layer: TileMapLayer
@export var height_layer: TileMapLayer # Levels above 0
@export var bridge_layer: TileMapLayer # Levels bridges are at
@export var art: Texture2D # Tiles to draw it with, arranged as GroundVisual says
@export var trees: Texture2D # Walls are trees with it, else rock
@export var prints := &"" # What feet leave in its ground: a kind of Footprints
@export var is_dark := false # Only what glows can be seen
@export var music := "field" # File in assets/music
@export var below := "" # Name of the room that lies under its pits. They are deadly without one
@export var below_offset := Vector2i.ZERO # What to add to a cell to get the one below it
@export var map_name := "" # Rooms with the same one are on one map, also where they lie apart. Shown as its title
@export var land := "" # Retrace goes back to where she came into it. Without one, that is the area
@export var area := "" # Rooms with the same one belong together. Without one, the room is an area of its own

var _mounds := Mounds.new(self)
var _footprints := Footprints.new(self)
var _lands: Dictionary[Vector2i, LandLook] = {} # Cells near the edge that look like the land beside it
var _own_land: LandLook
var _looks: Dictionary[Vector2i, GroundVisual.Look] = {}
var _lasting: Array[StringName] = [] # Names of things that stay gone
var _broken: Array[StringName] = [] # Names of objects to bring back
var _kept: Array[Body] = [] # Added while playing, such as what bosses leave
var _visitors: Dictionary[Body, Room] = {} # Things from above, and where they came from
var _living: Array[StringName] = [] # Names of enemies, which come back when she changes areas


func _ready() -> void:
	y_sort_enabled = true
	_read_layers()
	add_child(GroundVisual.new(self, _own_look(), _looks, _lands))
	add_child(_mounds)
	add_child(_footprints)
	for child in get_children():
		if child is not Body: continue
		if child.stays_gone(): _lasting.append(child.name)
		elif child is Actor: _living.append(child.name)
		_place(child)
	if is_dark: add_child(Darkness.new(self))
	splashed.connect(_on_splashed)


func set_running(is_running: bool):
	if not is_running: _footprints.clear()
	process_mode = PROCESS_MODE_INHERIT if is_running else PROCESS_MODE_DISABLED


# Shows it as it is now. Its bodies only show themselves in their own ticks, which come later
func appear():
	for body: Body in bodies.duplicate(): body.appear()
	_mounds.update()
	show()


# What stays changed when the player leaves
func to_data() -> Dictionary:
	var states := {}
	for child in get_children():
		if child is not Body or child is Actor or child in _visitors: continue
		var state: Dictionary = child.to_data()
		if state: states[child.name] = state
	var kept := []
	for body in _kept:
		if not is_instance_valid(body) or body.is_queued_for_deletion(): continue
		kept.append({"scene": body.scene_file_path, "x": body.position.x, "y": body.position.y, "elevation": body.elevation})
	return {"gone": _lasting.filter(_is_gone), "states": states, "kept": kept}


# Skips what isn't in the room any more
func load_data(data: Dictionary):
	for body_name in data.get("gone", []): if has_node(NodePath(body_name)): get_node(NodePath(body_name)).queue_free()
	var states: Dictionary = data.get("states", {})
	for body_name in states: if has_node(NodePath(body_name)): (get_node(NodePath(body_name)) as Body).load_data(states[body_name])
	for lying: Dictionary in data.get("kept", []):
		if not ResourceLoader.exists(lying.scene): continue
		var body: Body = load(lying.scene).instantiate()
		body.position = Vector2(lying.x, lying.y)
		admit(body, lying.elevation)
		keep(body)
	for item: String in data.get("found", []): for child in get_children(): if child is QuestGiver: child.note("fetch", item)


# Once all rooms they are tied to are loaded, too
func settle_bodies():
	for body: Body in bodies.duplicate(): body.settle()


# Whether someone in saved data of a room waits for something to be done
static func has_open_quest(data: Dictionary) -> bool:
	return data.get("states", {}).values().any(func(state: Dictionary) -> bool: return state.get("has_started", false) and not state.get("is_taken", false))


# Saves something that wasn't there at the start, until it is gone. It returns here when it falls into a hole
func keep(body: Body):
	body.set_home()
	_kept.append(body)


# Puts broken objects back where they started, so no puzzle loses what it needs. What is fixed,
# such as a cracked wall, stays broken, but bushes grow again
func bring_back_broken():
	_bring_back(_broken)
	_broken.clear()


# Enemies that died, and the others back to where they started
func bring_back_living():
	for body_name in _living: if not _is_gone(body_name): (get_node(NodePath(body_name)) as Actor).start_over()
	_bring_back(_living.filter(_is_gone))


# Objects that can be moved, to where they started
func put_back_moved():
	for child in get_children():
		if child is not Body or child is Actor or child is Pickup or child.is_fixed or child.is_queued_for_deletion() or child.is_carried(): continue
		if _has_moved(child): child.go_home()


# Whether falling into a pit there leads to the room below
func is_drop(cell: Vector2i) -> bool:
	return below != "" and ground_at(cell) == Ground.PIT


# For something from another room, which stays until it is taken back
func take_in(body: Body, cell: Vector2i):
	var from := body.space as Room
	if from._visitors.has(body): # It fell through more than one floor, and goes back to where it started
		var first := from._visitors[body]
		from._visitors.erase(body)
		from = first
	body.space.bodies.erase(body)
	body.space = null
	body.reparent(self, false)
	body.global_position = center_of(cell)
	admit(body, height_at(cell) + DROP_HEIGHT)
	body.is_grounded = false
	body._home = Vector3(body.global_position.x, body.global_position.y, height_at(cell))
	_visitors[body] = from


# So a puzzle can be tried again
func send_back_visitors():
	for body in _visitors:
		if not is_instance_valid(body): continue
		_visitors[body]._bring_back([body.name] as Array[StringName])
		body.queue_free()
	_visitors.clear()


func _has_moved(body: Body) -> bool:
	return body.home().distance_to(Vector3(body.global_position.x, body.global_position.y, body.elevation)) > 1.0


func look_of(cell: Vector2i) -> GroundVisual.Look:
	return _looks.get(cell, GroundVisual.Look.NATURAL)


# Nothing where people built something, or on ice, bridges and the like
func prints_at(cell: Vector2i) -> StringName:
	return land_at(cell).prints if ground_at(cell) == Ground.FLOOR and look_of(cell) == GroundVisual.Look.NATURAL and bridge_height(cell) == -INF else &""


# What it is drawn with there
func land_at(cell: Vector2i) -> LandLook:
	return _lands[cell] if _lands.has(cell) else _own_look()


# The map may ask before the room is ready
func _own_look() -> LandLook:
	if not _own_land: _own_land = LandLook.new(art, trees, prints)
	return _own_land


func area_name() -> String:
	return area if area else String(name)


func land_name() -> String:
	return land if land else area_name()


func _bring_back(names: Array[StringName]):
	if not names: return
	var fresh := _fresh_copy()
	for body_name in names:
		var body: Body = fresh.get_node(NodePath(body_name))
		fresh.remove_child(body)
		body.owner = null
		_place(body)
	fresh.free()


# Hook: this room as it was at the start, outside the tree
func _fresh_copy() -> Room:
	return load(scene_file_path).instantiate()


func _place(body: Body):
	admit(body)
	body.set_home()
	if not body.stays_gone() and body is not Actor: body.broken.connect(_broken.append.bind(body.name))


func _is_gone(body_name: StringName) -> bool:
	return not has_node(NodePath(body_name)) or get_node(NodePath(body_name)).is_queued_for_deletion()


# Hook
func _read_layers():
	for cell in ground_layer.get_used_cells():
		_ground[cell] = ground_layer.get_cell_tile_data(cell).get_custom_data(GROUND_DATA)
	for cell in height_layer.get_used_cells():
		_levels[cell] = height_layer.get_cell_tile_data(cell).get_custom_data(LEVEL_DATA)
	for cell in bridge_layer.get_used_cells():
		_bridges[cell] = bridge_layer.get_cell_tile_data(cell).get_custom_data(LEVEL_DATA)
	for layer: TileMapLayer in [ground_layer, height_layer, bridge_layer]: layer.hide()


func _on_splashed(body: Body):
	Effect.play_around(self, SPLASH, body.global_position, body.elevation, SPLASH_MIDDLE, SPLASH_DEPTH)
