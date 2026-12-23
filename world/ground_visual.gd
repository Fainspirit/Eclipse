class_name GroundVisual extends Node2D

# Draws a space's ground with heights. Raised ground is drawn in slices, one per row and level,
# which are y-sorted with the bodies: see BodyVisual. Every tile sheet has the same layout

const TILE = Space.TILE
const WATER_FRAMES = 4
const WATER_FRAME_SECONDS = 0.3 # Placeholder
const LEVEL_LIGHT = 0.07 # How much brighter each level is
const DECOR_CHANCE = 14 # One in this many floor tiles has something on it, placeholder

# Tiles in the sheet. Patterns repeat over several tiles
const FLOOR = Rect2i(0, 0, 4, 2)
const WALL_TOP = Rect2i(4, 0, 4, 2)
const WALL_UPPER = Rect2i(0, 2, 4, 1)
const WALL_LOWER = Rect2i(4, 5, 4, 1)
const CLIFF = Rect2i(4, 2, 4, 1)
const WATER = Vector2i(0, 3) # The frames are next to each other
const ICE = Vector2i(4, 3)
const PUDDLE = Vector2i(5, 3)
const CRACKS = Vector2i(6, 3)
const PIT = Vector2i(0, 4)
const PIT_TOP = Vector2i(1, 4)
const STAIRS = Vector2i(2, 4) # Two tiles tall
const BRIDGE_ACROSS = Vector2i(3, 4) # Leads east and west
const VINES = Vector2i(4, 4)
const BRIDGE_ALONG = Vector2i(5, 4) # Leads north and south
const WALL_EDGES = Vector2i(0, 6) # North, east, south and west, next to each other
const LEDGE_EDGES = Vector2i(4, 6)
const HOLE_EDGES = Vector2i(0, 7) # Around water and pits
const ICE_EDGES = Vector2i(0, 11)
const WALL_CORNERS = Vector2i(0, 8) # In the order of CORNERS: four outer ones, then four inner ones
const HOLE_CORNERS = Vector2i(0, 9)
const LEDGE_CORNERS = Vector2i(0, 10)
const ICE_CORNERS = Vector2i(0, 12)
const WALL_UPPER_SIDES = Vector2i(4, 11) # West and east
const WALL_LOWER_SIDES = Vector2i(6, 11)
const CLIFF_SIDES = Vector2i(0, 13)
const CLIFF_LIP = Rect2i(2, 13, 4, 1) # What hangs over the top of a cliff
const SHADOW = Vector2i(4, 7)
const DECOR: Array[Vector2i] = [Vector2i(0, 5), Vector2i(1, 5), Vector2i(3, 5), Vector2i(5, 7), Vector2i(6, 7), Vector2i(7, 7), Vector2i(6, 7), Vector2i(7, 7)]
const SIDES: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
const CORNERS: Array[Vector2i] = [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1)]

var _space: Space
var _art: Texture2D
var _size: Vector2i # Cells
var _rows: Dictionary[int, Array] = {} # Everything to draw again when a row changes
var _water := Node2D.new()
var _low_bridges := Node2D.new()
var _water_cells: Array[Vector2i] = [] # At level 0
var _is_water_known := false
var _water_frame := 0
var _seconds := 0.0


func _init(space: Space, art: Texture2D) -> void:
	_space = space
	_art = art
	_size = Vector2i(space.size / TILE)
	y_sort_enabled = true


func _ready() -> void:
	for row in _size.y:
		_rows[row] = []
		_add_canvas(row, 0.0, _draw_flat.bind(row)).z_index = -1
	for canvas: Node2D in [_water, _low_bridges]:
		canvas.z_index = -1
		canvas.y_sort_enabled = false
		canvas.position.y = _space.size.y # Later than the flat ground
		add_child(canvas)
	_low_bridges.position.y += 1.0
	_water.draw.connect(_draw_water)
	_low_bridges.draw.connect(_draw_low_bridges)
	for row in _size.y:
		for level in range(1, Space.HIGHEST_LEVEL + 2):
			_add_canvas(row, (row + level - 1) * TILE, _draw_slice.bind(row, level))
			_add_canvas(row, (row + level) * TILE - 15.0, _draw_bridges.bind(row, level))
	_space.ground_changed.connect(_on_ground_changed)


func _process(delta: float) -> void:
	_seconds += delta
	var frame := int(_seconds / WATER_FRAME_SECONDS) % WATER_FRAMES
	if frame == _water_frame: return
	_water_frame = frame
	_water.queue_redraw()


# `draw_action` gets the canvas as its first argument
func _add_canvas(row: int, y: float, draw_action: Callable) -> Node2D:
	var canvas := Node2D.new()
	canvas.position.y = y
	canvas.draw.connect(func(): draw_action.call(canvas))
	add_child(canvas)
	_rows[row].append(canvas)
	return canvas


# Edges and walls also depend on the rows around them
func _on_ground_changed(cell: Vector2i):
	for row in range(cell.y - 2, cell.y + 2):
		for canvas: Node2D in _rows.get(row, []): canvas.queue_redraw()
	_is_water_known = false # Many cells can change at once, so look when drawing
	_water.queue_redraw()
	_low_bridges.queue_redraw()


func _find_water():
	_is_water_known = true
	var is_low_water := func(cell: Vector2i) -> bool: return _space.ground_at(cell) == Space.Ground.WATER and _space.level_at(cell) == 0
	_water_cells = _space.cells_with(Space.Ground.WATER).filter(is_low_water)


# --- Canvases ---


func _draw_flat(canvas: Node2D, row: int):
	for column in _size.x:
		var cell := Vector2i(column, row)
		if _space.level_at(cell) == 0: _draw_ground(canvas, cell, cell * TILE)


func _draw_water():
	if not _is_water_known: _find_water()
	for cell in _water_cells: _draw_ground(_water, cell, Vector2(cell * TILE) - _water.position)


func _draw_low_bridges():
	for cell in _space.bridged_cells():
		if _space.bridge_height(cell) == 0.0: _draw_bridge(_low_bridges, cell, Vector2(cell * TILE) - _low_bridges.position)


func _draw_slice(canvas: Node2D, row: int, level: int):
	for column in _size.x:
		var cell := Vector2i(column, row)
		var place := Vector2(column * TILE, (row - level) * TILE - canvas.position.y)
		if _space.ground_at(cell) == Space.Ground.STAIRS and _space.level_at(cell) == level - 1:
			var target := Rect2(place, Vector2(TILE, TILE * 2))
			canvas.draw_texture_rect_region(_art, target, Rect2(STAIRS * TILE, target.size))
		if _space.level_at(cell) < level: continue
		var below := place + Vector2(0, TILE)
		_draw_tile(canvas, _pattern(CLIFF, cell), below)
		_draw_sides(canvas, CLIFF_SIDES, below, func(side: Vector2i) -> bool: return _level_beside(cell, side) >= level)
		if _space.level_at(cell) == level and _space.ground_at(cell) != Space.Ground.WALL: _draw_tile(canvas, _pattern(CLIFF_LIP, cell), below)
		if _space.can_climb(cell): _draw_tile(canvas, VINES, below)
		if _space.level_at(cell) == level: _draw_ground(canvas, cell, place)


func _draw_bridges(canvas: Node2D, row: int, level: int):
	for column in _size.x:
		var cell := Vector2i(column, row)
		if _space.bridge_height(cell) != level * TILE: continue
		_draw_bridge(canvas, cell, Vector2(column * TILE, (row - level) * TILE - canvas.position.y))


# --- Tiles ---


func _draw_ground(canvas: Node2D, cell: Vector2i, place: Vector2):
	var ground := _space.ground_at(cell)
	var level := _space.level_at(cell)
	var light := Color.WHITE * (1.0 + LEVEL_LIGHT * level)
	light.a = 1.0
	if ground == Space.Ground.WALL:
		_draw_wall(canvas, cell, place, light)
		return
	match ground:
		Space.Ground.WATER: _draw_tile(canvas, WATER + Vector2i(_water_frame, 0), place, light)
		Space.Ground.PIT: _draw_tile(canvas, PIT if _is_like(cell, Vector2i.UP) else PIT_TOP, place)
		Space.Ground.ICE: _draw_tile(canvas, ICE, place, light)
		_: _draw_tile(canvas, _pattern(FLOOR, cell), place, light)
	match ground:
		Space.Ground.PUDDLE: _draw_tile(canvas, PUDDLE, place)
		Space.Ground.WEAK: _draw_tile(canvas, CRACKS, place)
		Space.Ground.FLOOR: _draw_decor(canvas, cell, place)
	if ground in [Space.Ground.WATER, Space.Ground.PIT]:
		_draw_edges(canvas, HOLE_EDGES, HOLE_CORNERS, place, light, _continues.bind(cell))
	if ground == Space.Ground.ICE: _draw_edges(canvas, ICE_EDGES, ICE_CORNERS, place, light, _continues.bind(cell))
	if level > 0: _draw_edges(canvas, LEDGE_EDGES, LEDGE_CORNERS, place, light, _is_level_or_stairs.bind(cell))
	if _ground_beside(cell, Vector2i.UP) == Space.Ground.WALL or _level_beside(cell, Vector2i.UP) > level:
		_draw_tile(canvas, SHADOW, place)


# The two southernmost cells of a wall show its front
func _draw_wall(canvas: Node2D, cell: Vector2i, place: Vector2, light: Color):
	var is_same := _continues.bind(cell)
	if not is_same.call(Vector2i.DOWN):
		_draw_tile(canvas, _pattern(WALL_LOWER, cell), place, light)
		_draw_sides(canvas, WALL_LOWER_SIDES, place, is_same)
	elif not is_same.call(Vector2i.DOWN * 2):
		_draw_tile(canvas, _pattern(WALL_UPPER, cell), place, light)
		_draw_sides(canvas, WALL_UPPER_SIDES, place, is_same)
		if not is_same.call(Vector2i.UP): _draw_tile(canvas, WALL_EDGES, place, light)
	else:
		_draw_tile(canvas, _pattern(WALL_TOP, cell), place, light)
		_draw_edges(canvas, WALL_EDGES, WALL_CORNERS, place, light, is_same)


# `is_same` gets the way to a neighbor and returns whether the ground goes on there
func _draw_edges(canvas: Node2D, edges: Vector2i, corners: Vector2i, place: Vector2, light: Color, is_same: Callable):
	for i in SIDES.size():
		if not is_same.call(SIDES[i]): _draw_tile(canvas, edges + Vector2i(i, 0), place, light)
	for i in CORNERS.size():
		var is_beside_same: bool = is_same.call(Vector2i(CORNERS[i].x, 0))
		if is_beside_same != is_same.call(Vector2i(0, CORNERS[i].y)): continue
		if not is_beside_same: _draw_tile(canvas, corners + Vector2i(i, 0), place, light)
		elif not is_same.call(CORNERS[i]): _draw_tile(canvas, corners + Vector2i(i + CORNERS.size(), 0), place, light)


func _draw_sides(canvas: Node2D, tiles: Vector2i, place: Vector2, is_same: Callable):
	if not is_same.call(Vector2i.LEFT): _draw_tile(canvas, tiles, place)
	if not is_same.call(Vector2i.RIGHT): _draw_tile(canvas, tiles + Vector2i.RIGHT, place)


func _draw_decor(canvas: Node2D, cell: Vector2i, place: Vector2):
	var number := absi(hash(cell))
	if number % DECOR_CHANCE == 0: _draw_tile(canvas, DECOR[(number / DECOR_CHANCE) % DECOR.size()], place)


func _draw_bridge(canvas: Node2D, cell: Vector2i, place: Vector2):
	var is_along := _bridge_length(cell, Vector2i.DOWN) > _bridge_length(cell, Vector2i.RIGHT)
	_draw_tile(canvas, BRIDGE_ALONG if is_along else BRIDGE_ACROSS, place)


func _bridge_length(cell: Vector2i, way: Vector2i) -> int:
	var length := 1
	for side: Vector2i in [way, -way]:
		var next := cell + side
		while _space.bridge_height(next) == _space.bridge_height(cell):
			length += 1
			next += side
	return length


func _draw_tile(canvas: Node2D, tile: Vector2i, place: Vector2, light := Color.WHITE):
	canvas.draw_texture_rect_region(_art, Rect2(place, Vector2(TILE, TILE)), Rect2(tile * TILE, Vector2(TILE, TILE)), light)


func _pattern(tiles: Rect2i, cell: Vector2i) -> Vector2i:
	return tiles.position + Vector2i(posmod(cell.x, tiles.size.x), posmod(cell.y, tiles.size.y))


# --- Neighbors. Past the edge, everything goes on as it was ---


func _is_like(cell: Vector2i, side: Vector2i) -> bool:
	return _ground_beside(cell, side) == _space.ground_at(cell) and _level_beside(cell, side) == _space.level_at(cell)


# Ice floats on water, so there is no shore between them
func _continues(side: Vector2i, cell: Vector2i) -> bool:
	if _is_like(cell, side): return true
	var pair: Array[Space.Ground] = [_space.ground_at(cell), _ground_beside(cell, side)]
	return Space.Ground.ICE in pair and Space.Ground.WATER in pair and _level_beside(cell, side) == _space.level_at(cell)


func _is_level_or_stairs(side: Vector2i, cell: Vector2i) -> bool:
	return _level_beside(cell, side) >= _space.level_at(cell) or _ground_beside(cell, side) == Space.Ground.STAIRS


func _ground_beside(cell: Vector2i, side: Vector2i) -> Space.Ground:
	return _space.ground_at((cell + side).clamp(Vector2i.ZERO, _size - Vector2i.ONE))


func _level_beside(cell: Vector2i, side: Vector2i) -> int:
	return _space.level_at((cell + side).clamp(Vector2i.ZERO, _size - Vector2i.ONE))
