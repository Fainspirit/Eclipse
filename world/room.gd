class_name Room extends Space

# One screen or more of the world, with its origin at the top left. Reads its ground from tile
# layers, which are only for editing, and draws it with heights. Child bodies live in it

const GROUND_DATA = "ground" # TileSet custom data: a Space.Ground
const LEVEL_DATA = "level" # TileSet custom data, for the height and bridge layers
const ART = preload("res://assets/art/placeholder_tiles.png")
const CLIFF = Vector2i(0, 1) # Tiles in ART. Row 0 has one per Space.Ground
const BRIDGE = Vector2i(1, 1)
const VINES = Vector2i(2, 1)
const LEVEL_TINT = Color(1.0, 0.94, 0.72) # Applied once per level, so higher ground looks different

@export var ground_layer: TileMapLayer
@export var height_layer: TileMapLayer # Levels above 0
@export var bridge_layer: TileMapLayer # Levels bridges are at
@export var is_dark := false # Only what glows can be seen

var _flat: Node2D # Ground at level 0, below everything
var _slices: Array[Node2D] = []


func _ready() -> void:
	y_sort_enabled = true
	_read_layers()
	_add_slices()
	ground_changed.connect(_redraw)
	for child in get_children():
		if child is not Body: continue
		admit(child)
		child.set_home()
	if is_dark: add_child(Darkness.new(self))


func set_running(is_running: bool):
	process_mode = PROCESS_MODE_INHERIT if is_running else PROCESS_MODE_DISABLED


func _read_layers():
	for cell in ground_layer.get_used_cells():
		_ground[cell] = ground_layer.get_cell_tile_data(cell).get_custom_data(GROUND_DATA)
	for cell in height_layer.get_used_cells():
		_levels[cell] = height_layer.get_cell_tile_data(cell).get_custom_data(LEVEL_DATA)
	for cell in bridge_layer.get_used_cells():
		_bridges[cell] = bridge_layer.get_cell_tile_data(cell).get_custom_data(LEVEL_DATA)
	for layer: TileMapLayer in [ground_layer, height_layer, bridge_layer]: layer.hide()


# --- Drawing ---


# One slice per row and level, y-sorted with the bodies: see BodyVisual
func _add_slices():
	_flat = Node2D.new()
	_flat.z_index = -1
	_flat.draw.connect(_draw_flat)
	add_child(_flat)
	for row in int(size.y / TILE):
		for level in range(1, HIGHEST_LEVEL + 2):
			var slice := Node2D.new()
			slice.position.y = (row + level - 1) * TILE
			slice.draw.connect(_draw_slice.bind(slice, row, level))
			add_child(slice)
			_slices.append(slice)
			var bridge := Node2D.new()
			bridge.position.y = (row + level) * TILE - 7.5
			bridge.draw.connect(_draw_bridges.bind(bridge, row, level))
			add_child(bridge)
			_slices.append(bridge)


func _redraw():
	_flat.queue_redraw()
	for slice in _slices: slice.queue_redraw()


func _draw_flat():
	for row in int(size.y / TILE):
		for column in int(size.x / TILE):
			var cell := Vector2i(column, row)
			if ground_at(cell) != Ground.STAIRS: _draw_tile(_flat, Vector2i(ground_at(cell), 0), cell * TILE)
			else: _draw_tile(_flat, Vector2i.ZERO, cell * TILE)
			if bridge_height(cell) == 0.0: _draw_tile(_flat, BRIDGE, cell * TILE)


func _draw_slice(slice: Node2D, row: int, level: int):
	var up := -slice.position.y
	for column in int(size.x / TILE):
		var cell := Vector2i(column, row)
		var place := Vector2(column * TILE, (row - level) * TILE + up)
		if ground_at(cell) == Ground.STAIRS and level_at(cell) == level - 1:
			var region := Rect2(Vector2(Ground.STAIRS * TILE, 0), Vector2(TILE, TILE))
			slice.draw_texture_rect_region(ART, Rect2(place, Vector2(TILE, TILE * 2)), region)
		if level_at(cell) < level: continue
		_draw_tile(slice, CLIFF, place + Vector2(0, TILE))
		if can_climb(cell): _draw_tile(slice, VINES, place + Vector2(0, TILE))
		if level_at(cell) == level and ground_at(cell) != Ground.STAIRS: _draw_tile(slice, Vector2i(ground_at(cell), 0), place, _tint_of(level))


func _draw_bridges(slice: Node2D, row: int, level: int):
	for column in int(size.x / TILE):
		if bridge_height(Vector2i(column, row)) != level * TILE: continue
		_draw_tile(slice, BRIDGE, Vector2(column * TILE, (row - level) * TILE - slice.position.y))


func _draw_tile(canvas: Node2D, tile: Vector2i, place: Vector2, tint := Color.WHITE):
	canvas.draw_texture_rect_region(ART, Rect2(place, Vector2(TILE, TILE)), Rect2(tile * TILE, Vector2(TILE, TILE)), tint)


func _tint_of(level: int) -> Color:
	var tint := Color(1.25, 1.2, 1.1)
	for i in level: tint *= LEVEL_TINT
	return tint
