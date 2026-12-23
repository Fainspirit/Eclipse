class_name Room extends Space

# One screen or more of the world, with its origin at the top left. Reads its ground from tile
# layers, which are only for editing; a GroundVisual draws it. Child bodies live in it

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
@export var is_dark := false # Only what glows can be seen

var _broken: Array[StringName] = [] # Names of objects to bring back


func _ready() -> void:
	y_sort_enabled = true
	_read_layers()
	add_child(GroundVisual.new(self, art, trees))
	add_child(Mounds.new(self))
	for child in get_children():
		if child is Body: _place(child)
	if is_dark: add_child(Darkness.new(self))
	splashed.connect(_on_splashed)


func set_running(is_running: bool):
	process_mode = PROCESS_MODE_INHERIT if is_running else PROCESS_MODE_DISABLED


# Puts broken objects back where they started, so no puzzle loses what it needs. What is fixed,
# such as a cracked wall, stays broken
func bring_back_broken():
	if not _broken: return
	var fresh: Room = load(scene_file_path).instantiate()
	for body_name in _broken:
		var body: Body = fresh.get_node(NodePath(body_name))
		fresh.remove_child(body)
		body.owner = null
		_place(body)
	_broken.clear()
	fresh.free()


func _place(body: Body):
	admit(body)
	body.set_home()
	if not body.is_fixed and body is not Actor: body.broken.connect(_broken.append.bind(body.name))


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
