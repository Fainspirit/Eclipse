class_name GroundVisual extends Node2D

# Draws a space's ground with heights. Raised ground is drawn in slices, one per row and level,
# which are y-sorted with the bodies: see BodyVisual. Every tile sheet has the same layout.
# Where kinds of ground meet, each quarter of a tile gets its own shape. What is past the edge is
# see-through, so whatever lies there is drawn first

# The shape of a quarter of a tile, going by the neighbors at its corner: nothing ends there, the
# ground above or below it ends, the ground beside it ends, both end, or only the diagonal one
enum Shape { FULL, ACROSS, UPRIGHT, OUTER, INNER }
enum Look { NATURAL, PATH, PAVING, MASONRY, HOUSE, PLANKS } # What people made of a cell. Masonry and houses are walls, the others floor
enum WallPart { NONE, LOWER, UPPER, TOP } # The two southernmost cells of a wall show its front

const TILE = Space.TILE
const HALF = TILE / 2
const WATER_FRAMES = 4
const WATER_FRAME_SECONDS = 0.3 # Placeholder
const LEVEL_LIGHT = 0.07 # How much brighter each level is
const DECOR_CHANCE = 14 # One in this many floor tiles has something on it, placeholder
const TREES = 4 # Different ones, in the first row of their sheet
const TREE_SIZE = Vector2(96, 104) # Pixels. The foot is in the middle
const TREE_FOOT = 100.0 # Pixels from the top. Below it is only shadow
const BUSHES = Vector2(0, 104) # Where they are in the sheet, one tile each
const FOREST_FLOOR = Vector2(128, 104) # Between the trunks
const LITTER = Vector2(160, 104) # Shade and leaves around the trunks, one tile per Shape. May be empty
const LITTERS: Array[int] = [0, 5, 6] # Tiles of it that are FULL
const TREES_BEYOND = 1 # Rows of trees past the southern edge of a room that reach into it
const DETAIL_CHANCE = 3 # And one in this many a detail that hides how the pattern repeats

const PATH = Vector2i(0, 29) # A set, one per Shape
const PAVING = Vector2i(0, 30)
const PLANKS = Vector2i(0, 49)
const BUILT_FLOORS: Dictionary[Look, Vector2i] = {Look.PATH: PATH, Look.PAVING: PAVING, Look.PLANKS: PLANKS}
const FIRST_WALL_ROW = 4 # Of the natural wall
const BUILT_WALLS: Dictionary[Look, int] = {Look.MASONRY: 31, Look.HOUSE: 40} # Their first rows. Arranged as the natural wall's
const BUILT_LOW_FRONT = 8 # Rows further down

# Tiles in the sheet. Patterns repeat over several tiles
const FLOOR = Rect2i(0, 0, 8, 4)
const CLIFF = Rect2i(4, 4, 4, 1)
const CLIFF_ENDS = Rect2i(4, 5, 4, 1) # The left half ends in the west, the right half in the east
const CLIFF_FEET = Rect2i(0, 13, 4, 1) # Ends at the bottom of a cliff
const CLIFF_BOTTOM = Rect2i(0, 28, 4, 1) # Where a cliff stands on the ground below
const LIP = Rect2i(0, 12, 4, 1) # What hangs over the top of a cliff
const LIP_ENDS = Rect2i(4, 12, 4, 1)
const FRONT = Rect2i(0, 10, 4, 2) # Of a wall: its upper and its lower part
const FRONT_ENDS = Rect2i(4, 10, 4, 2)
const LOW_FRONT = Rect2i(0, 27, 4, 1) # Of a wall that is only one cell deep
const LOW_FRONT_ENDS = Rect2i(4, 27, 4, 1)
const WALL_TOP: Array[Rect2i] = [Rect2i(0, 4, 4, 2), Rect2i(0, 6, 4, 2), Rect2i(4, 6, 4, 2), Rect2i(0, 8, 4, 2), Rect2i(4, 8, 4, 2)] # One per Shape
const SHADOW = Vector2i(4, 13)
const SHADOW_ENDS = Vector2i(5, 13)
const NOOK = Vector2i(6, 13) # Shade on a front, beside something that reaches further south
const DETAILS = Rect2i(0, 14, 8, 1)
const STAIRS = Vector2i(5, 15) # Two tiles tall
const STAIRS_MIDDLE = Vector2i(6, 15) # With more stairs beside them
const LANDING = Vector2i(7, 15) # Ground over the highest step
const VINES = Vector2i(7, 16)
const DECOR: Array[Vector2i] = [Vector2i(5, 17), Vector2i(6, 17), Vector2i(7, 17), Vector2i(5, 18), Vector2i(6, 18), Vector2i(7, 18), Vector2i(6, 18), Vector2i(7, 18)]

# Sets of tiles next to each other, one per Shape
const WATER = Vector2i(0, 15) # The frames are below each other
const PIT = Vector2i(0, 19)
const PIT_TOP = Vector2i(0, 20)
const ICE = Vector2i(0, 21)
const FLOE = Vector2i(-1, 22) # Ice where it meets water. There is no FULL one
const WEAK = Vector2i(0, 23)
const LEDGE = Vector2i(0, 24) # The rim of raised ground
const BRIDGE_ACROSS = Vector2i(0, 25) # Leads east and west
const BRIDGE_ALONG = Vector2i(0, 26) # Leads north and south
const PUDDLES = Rect2i(0, 50, 1, 4) # Different sets below each other. Puddles side by side are one pool
const PUDDLE_ALONE = Vector2i(5, 0) # From the start of a set
const FLOE_BESIDE_LAND = Vector2i(4, 22) # Land beside it, water above or below
const FLOE_BESIDE_WATER = Vector2i(5, 22) # The other way around

const CORNERS: Array[Vector2i] = [Vector2i(-1, -1), Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1)]
const LEDGE_CUT: Array[int] = [9, 7, 5, 4, 4, 3, 3, 2] # Pixels missing beside raised ground, for each row from its corner on. The last one goes on

var _space: Space
var _own_land: LandLook
var _lands: Dictionary[Vector2i, LandLook] # Cells near the edge that look like the land beside it
var _land: LandLook # Of the cell that is being drawn
var _looks: Dictionary[Vector2i, Look] # Cells without one are natural
var _size: Vector2i # Cells
var _rows: Dictionary[int, Array] = {} # Everything to draw again when a row changes
var _water := Node2D.new()
var _low_bridges := Node2D.new()
var _water_cells: Array[Vector2i] = [] # At level 0
var _wall_parts: Dictionary[Vector2i, WallPart] = {} # Known ones, until the ground changes
var _is_water_known := false
var _water_frame := 0
var _seconds := 0.0


func _init(space: Space, land: LandLook, looks: Dictionary[Vector2i, Look] = {}, lands: Dictionary[Vector2i, LandLook] = {}) -> void:
	_looks = looks
	_own_land = land
	_land = land
	_lands = lands
	_space = space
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
			_add_canvas(row, Space.ground_sorting(row, level), _draw_slice.bind(row, level))
			_add_canvas(row, (row + level) * TILE - Space.BRIDGE_SORTING, _draw_bridges.bind(row, level))
	if _own_land.trees or _lands.values().any(func(land: LandLook) -> bool: return land.trees != null):
		for row in _size.y + TREES_BEYOND:
			for level in Space.HIGHEST_LEVEL + 1: _add_canvas(row, Space.standing_sorting(row, level), _draw_trees.bind(row, level))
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
	_rows.get_or_add(row, []).append(canvas)
	return canvas


# Edges and walls also depend on the cells around them, walls up to two rows further south
func _on_ground_changed(cell: Vector2i):
	for row in range(cell.y - 3, cell.y + 2):
		for canvas: Node2D in _rows.get(row, []): canvas.queue_redraw()
	_wall_parts.clear()
	_is_water_known = false # Many cells can change at once, so look when drawing
	_water.queue_redraw()
	_low_bridges.queue_redraw()


func _find_water():
	_is_water_known = true
	var cells := _space.cells_with(Space.Ground.WATER) + _space.cells_with(Space.Ground.ICE)
	_water_cells.assign(cells.filter(_is_afloat))


# --- Canvases ---


func _draw_flat(canvas: Node2D, row: int):
	for column in _size.x:
		var cell := Vector2i(column, row)
		if _space.level_at(cell) != 0: continue
		_land = _land_at(cell)
		_draw_floor(canvas, cell, cell * TILE)
		if not _is_afloat(cell): _draw_ground(canvas, cell, cell * TILE)


func _draw_water():
	if not _is_water_known: _find_water()
	for cell in _water_cells:
		_land = _land_at(cell)
		_draw_ground(_water, cell, Vector2(cell * TILE) - _water.position)


func _draw_low_bridges():
	for cell in _space.bridged_cells():
		_land = _land_at(cell)
		if _space.bridge_height(cell) == 0.0: _draw_bridge(_low_bridges, cell, Vector2(cell * TILE) - _low_bridges.position)


func _draw_slice(canvas: Node2D, row: int, level: int):
	for column in _size.x:
		var cell := Vector2i(column, row)
		var cell_level := _space.level_at(cell)
		if cell_level < level - 1: continue
		_land = _land_at(cell)
		var place := Vector2(column * TILE, (row - level) * TILE - canvas.position.y)
		if cell_level == level - 1:
			if _space.ground_at(cell) == Space.Ground.STAIRS: _draw_stairs(canvas, cell, place)
			continue
		_draw_cliff(canvas, cell, place + Vector2(0, TILE), level)
		if cell_level > level: continue
		_draw_floor(canvas, cell, place)
		_draw_ground(canvas, cell, place)


func _draw_bridges(canvas: Node2D, row: int, level: int):
	for column in _size.x:
		var cell := Vector2i(column, row)
		if _space.bridge_height(cell) != level * TILE: continue
		_land = _land_at(cell)
		_draw_bridge(canvas, cell, Vector2(column * TILE, (row - level) * TILE - canvas.position.y))


# --- Kinds of ground ---


# Lies under every other kind, up to the rim of raised ground
func _draw_floor(canvas: Node2D, cell: Vector2i, place: Vector2):
	var tile := _pattern(FLOOR, cell)
	var level := _space.level_at(cell)
	var light := _light(level)
	var shapes: Array[Shape] = [Shape.FULL, Shape.FULL, Shape.FULL, Shape.FULL]
	if level > 0: shapes = _shapes(_is_level_or_leads_on.bind(cell))
	if shapes.max() == Shape.FULL:
		if _lands.has(cell): _draw_end_of_land(canvas, cell, tile, place, light)
		else: _draw_tile(canvas, tile, place, light)
		return
	for i in CORNERS.size():
		if shapes[i] == Shape.OUTER and CORNERS[i].y > 0: _draw_quarter(canvas, _pattern(CLIFF_ENDS, cell), CORNERS[i], place, light)
		_draw_ledge_quarter(canvas, tile, CORNERS[i], place, light, shapes[i])
		if shapes[i] != Shape.FULL: _draw_quarter(canvas, LEDGE + Vector2i(shapes[i], 0), CORNERS[i], place, light)


# The floor of the land beside, over the room's own where that begins
func _draw_end_of_land(canvas: Node2D, cell: Vector2i, tile: Vector2i, place: Vector2, light: Color):
	var shapes := _land_shapes(cell)
	if shapes.max() == Shape.FULL:
		_draw_tile(canvas, tile, place, light)
		return
	var land := _land
	_land = _own_land
	_draw_tile(canvas, tile, place, light)
	_land = land
	for i in CORNERS.size(): _draw_ragged_quarter(canvas, FLOOR, tile, shapes[i], CORNERS[i], place, light)


# Paths and paving change along the same line
func _draw_built_floor(canvas: Node2D, cell: Vector2i, tiles: Vector2i, place: Vector2, light: Color):
	var ends := _land_shapes(cell)
	if not _lands.has(cell) or ends.max() == Shape.FULL:
		_draw_shapes(canvas, tiles, place, light, _has_same_floor.bind(cell))
		return
	var land := _land
	_land = _own_land
	_draw_shapes(canvas, tiles, place, light, _has_same_floor.bind(cell))
	_land = land
	var shapes := _shapes(_has_same_floor.bind(cell))
	for i in CORNERS.size(): _draw_ragged_quarter(canvas, Rect2i(tiles, Vector2i(Shape.size(), 1)), tiles + Vector2i(shapes[i], 0), ends[i], CORNERS[i], place, light)


# `tile` is one of `tiles`, which are made ragged together
func _draw_ragged_quarter(canvas: Node2D, tiles: Rect2i, tile: Vector2i, shape: Shape, corner: Vector2i, place: Vector2, light: Color):
	var part := Rect2((corner + Vector2i.ONE) / 2 * HALF, Vector2(HALF, HALF))
	var from := Vector2((tile - tiles.position + Vector2i(0, shape * tiles.size.y)) * TILE) + part.position
	canvas.draw_texture_rect_region(_land.ragged(tiles), Rect2(place + part.position, part.size), Rect2(from, part.size), light)


# How the land of a cell ends there
func _land_shapes(cell: Vector2i) -> Array[Shape]:
	return _shapes(func(side: Vector2i) -> bool: return _land_at(_inside(cell + side)) == _land)


func _draw_ground(canvas: Node2D, cell: Vector2i, place: Vector2):
	var light := _light(_space.level_at(cell))
	match _space.ground_at(cell):
		Space.Ground.WALL: _draw_wall(canvas, cell, place, light)
		Space.Ground.WATER: _draw_shapes(canvas, WATER + Vector2i(0, _water_frame), place, light, _continues.bind(cell))
		Space.Ground.PIT: _draw_shapes(canvas, PIT if _is_like(Vector2i.UP, cell) else PIT_TOP, place, light, _continues.bind(cell))
		Space.Ground.ICE: _draw_ice(canvas, cell, place, light)
		Space.Ground.WEAK: _draw_shapes(canvas, WEAK, place, light, _is_like.bind(cell))
		Space.Ground.PUDDLE: _draw_puddle(canvas, cell, place, light)
		Space.Ground.FLOOR: _draw_open_floor(canvas, cell, place, light)
	if _is_shaded(cell): _draw_halves(canvas, SHADOW, SHADOW_ENDS, place, Color.WHITE, func(side: Vector2i) -> bool: return _is_shaded(_inside(cell + side)))


func _draw_wall(canvas: Node2D, cell: Vector2i, place: Vector2, light: Color):
	if _is_forest(cell):
		if _is_deep_in_forest(cell): canvas.draw_texture_rect_region(_land.trees, Rect2(place, Vector2(TILE, TILE)), Rect2(FOREST_FLOOR, Vector2(TILE, TILE)), light)
		else: _draw_litter(canvas, cell, place, light)
		return
	var part := _wall_part(cell)
	if part != WallPart.TOP:
		_draw_wall_front(canvas, cell, part, place, light)
		return
	var shapes := _shapes(func(side: Vector2i) -> bool: return _wall_part_beside(cell, side) == WallPart.TOP)
	if shapes.max() == Shape.FULL:
		_draw_tile(canvas, _pattern(_wall_tiles(WALL_TOP[Shape.FULL], cell), cell), place, light)
		return
	for i in CORNERS.size():
		if shapes[i] in [Shape.UPRIGHT, Shape.OUTER]: _draw_front_beside(canvas, cell, part, CORNERS[i], place, light)
		_draw_quarter(canvas, _pattern(_wall_tiles(WALL_TOP[shapes[i]], cell), cell), CORNERS[i], place, light)


# Trees in one row stand side by side, two cells each, and every next row is shifted by one, so
# each tree covers the gap behind it. They are sorted like someone standing in their row: who is
# north of them is behind them, who is south is in front
func _draw_trees(canvas: Node2D, row: int, level: int):
	var bottom := (row + 1 - level) * TILE - canvas.position.y
	var light := _light(level)
	for column in range(-1, _size.x + 1):
		var cell := Vector2i(column, row)
		var sheet := _land_at(_inside(cell)).trees
		if _stands_tree(cell, level):
			var tree := Rect2(Vector2(absi(hash(cell)) % TREES * TREE_SIZE.x, 0), TREE_SIZE)
			canvas.draw_texture_rect_region(sheet, Rect2(Vector2((column + 1) * TILE - TREE_SIZE.x / 2, bottom - TREE_FOOT), TREE_SIZE), tree, light)
		elif _has_forest(cell, level) and not _is_under_tree(cell, level):
			var bush := Rect2(BUSHES + Vector2(absi(hash(cell)) % TREES * TILE, 0), Vector2(TILE, TILE))
			canvas.draw_texture_rect_region(sheet, Rect2(Vector2(column * TILE, bottom - TILE), bush.size), bush, light)


# Whether a tree has its foot on this cell and the next to the east. It needs one more row of
# forest behind it, so its crown never hides much ground
func _stands_tree(cell: Vector2i, level: int) -> bool:
	if posmod(cell.x + cell.y, 2) != 0: return false
	for corner: Vector2i in [Vector2i.ZERO, Vector2i.RIGHT, Vector2i.UP, Vector2i(1, -1)]:
		if not _has_forest(cell + corner, level): return false
	return true


# By one in its own row or the next to the south
func _is_under_tree(cell: Vector2i, level: int) -> bool:
	for below in 2:
		for left in 2:
			if _stands_tree(cell + Vector2i(-left, below), level): return true
	return false


func _is_deep_in_forest(cell: Vector2i) -> bool:
	for y in range(-1, 2):
		for x in range(-1, 2):
			if not _has_forest(cell + Vector2i(x, y), _space.level_at(cell)): return false
	return true


func _has_forest(cell: Vector2i, level: int) -> bool:
	return _is_forest(_inside(cell)) and _space.level_at(_inside(cell)) == level


# Whether it is a wall of trees, not of rock or stones
func _is_forest(cell: Vector2i) -> bool:
	return _land_at(cell).trees != null and _space.ground_at(cell) == Space.Ground.WALL and _look_at(cell) == Look.NATURAL


# It ends where the wall beside it stops further north, and is shaded where that goes on
func _draw_wall_front(canvas: Node2D, cell: Vector2i, part: WallPart, place: Vector2, light: Color):
	for corner in CORNERS:
		var beside := _wall_part_beside(cell, Vector2i(corner.x, 0))
		_draw_front_beside(canvas, cell, part, corner, place, light)
		_draw_front(canvas, cell, cell.x, beside < part, corner, place, light)
		if beside > part and (corner.y > 0 or _is_like(Vector2i.UP, cell)): _draw_quarter(canvas, NOOK, corner, place)


# A front that stops further north goes on behind the wall at `cell`
func _draw_front_beside(canvas: Node2D, cell: Vector2i, part: WallPart, corner: Vector2i, place: Vector2, light: Color):
	var beside := _wall_part_beside(cell, Vector2i(corner.x, 0))
	if beside < part and beside != WallPart.NONE: _draw_front(canvas, cell + Vector2i(corner.x, 0), cell.x, false, corner, place, light)


# The front of the wall at `cell`, in another column if it goes on behind something there. The tops
# of the trees or rocks behind it can show over the upper part
func _draw_front(canvas: Node2D, cell: Vector2i, column: int, is_end: bool, corner: Vector2i, place: Vector2, light: Color):
	var is_upper := _wall_part(cell) == WallPart.UPPER
	var is_deep := _is_like(Vector2i.UP, cell)
	if is_upper and is_deep and not is_end: _draw_quarter(canvas, _pattern(_wall_tiles(WALL_TOP[Shape.FULL], cell), Vector2i(column, cell.y)), corner, place, light)
	var tiles := FRONT_ENDS if is_end else FRONT
	if not is_upper and not is_deep: tiles = LOW_FRONT_ENDS if is_end else LOW_FRONT
	_draw_quarter(canvas, _pattern(_wall_tiles(tiles, cell), Vector2i(column, 0 if is_upper else 1)), corner, place, light)


# One level of it, below the ground it carries
func _draw_cliff(canvas: Node2D, cell: Vector2i, place: Vector2, level: int):
	var light := _light(level)
	var is_same := func(side: Vector2i) -> bool: return _level_beside(cell, side) >= level
	var south := _level_beside(cell, Vector2i.DOWN)
	var is_built := _look_at(cell) in [Look.PAVING, Look.MASONRY]
	for corner in CORNERS:
		var beside := _level_beside(cell, Vector2i(corner.x, 0))
		var tiles := CLIFF_BOTTOM if south == level - 1 and corner.y > 0 else CLIFF
		if beside < level:
			tiles = CLIFF_FEET if south == level - 1 and corner.y > 0 else CLIFF_ENDS
			var shape := Shape.UPRIGHT if beside < level - 1 else Shape.FULL
			if level - 1 in [beside, south]: _draw_ledge_quarter(canvas, _pattern(FLOOR, cell), corner, place, _light(level - 1), shape)
		if is_built: tiles = _built_side(beside < level, _space.level_at(cell) == level, south == level - 1)
		_draw_quarter(canvas, _pattern(tiles, cell), corner, place, light)
		if beside >= level and south < level and is_same.call(Vector2i(corner.x, 1)): _draw_quarter(canvas, NOOK, corner, place)
	if _space.level_at(cell) == level and not is_built: _draw_halves(canvas, _pattern(LIP, cell), _pattern(LIP_ENDS, cell), place, light, is_same)
	if _space.can_climb(cell): _draw_tile(canvas, VINES, place, light)


# Ice and water share their shore. Where they meet, the ice has an edge of its own, over the water
func _draw_puddle(canvas: Node2D, cell: Vector2i, place: Vector2, light: Color):
	var tiles := PUDDLES.position + Vector2i(0, absi(hash(cell)) % PUDDLES.size.y)
	if _shapes(_is_like.bind(cell)).min() == Shape.OUTER: _draw_tile(canvas, tiles + PUDDLE_ALONE, place, light)
	else: _draw_shapes(canvas, tiles, place, light, _is_like.bind(cell))


func _draw_ice(canvas: Node2D, cell: Vector2i, place: Vector2, light: Color):
	var shapes := _shapes(_continues.bind(cell))
	var ice_shapes := _shapes(_is_like.bind(cell))
	for i in CORNERS.size():
		var shape := shapes[i]
		var ice_shape := ice_shapes[i]
		var tile := ICE + Vector2i(shape, 0)
		if shape != ice_shape:
			_draw_quarter(canvas, WATER + Vector2i(shape, _water_frame), CORNERS[i], place, light)
			tile = FLOE + Vector2i(ice_shape, 0)
			if shape == Shape.UPRIGHT: tile = FLOE_BESIDE_LAND
			if shape == Shape.ACROSS: tile = FLOE_BESIDE_WATER
		_draw_quarter(canvas, tile, CORNERS[i], place, light)


# --- Things on the ground ---


# Raised paving and masonry stand on masonry
func _built_side(is_end: bool, is_top: bool, is_bottom: bool) -> Rect2i:
	var tiles := FRONT_ENDS if is_end else FRONT
	var row := tiles.position.y - FIRST_WALL_ROW + (0 if is_top else 1)
	if is_top and is_bottom: row = BUILT_LOW_FRONT
	return Rect2i(tiles.position.x, BUILT_WALLS[Look.MASONRY] + row, tiles.size.x, 1)


func _draw_stairs(canvas: Node2D, cell: Vector2i, place: Vector2):
	var light := _light(_space.level_at(cell))
	for half in 2:
		var below := Vector2i(0, half)
		_draw_halves(canvas, STAIRS_MIDDLE + below, STAIRS + below, place + Vector2(below * TILE), light, _is_like.bind(cell))
	_draw_tile(canvas, LANDING, place, _light(_space.level_at(cell) + 1))


func _draw_open_floor(canvas: Node2D, cell: Vector2i, place: Vector2, light: Color):
	var look := _look_at(cell)
	if BUILT_FLOORS.has(look): _draw_built_floor(canvas, cell, BUILT_FLOORS[look], place, light)
	else:
		if _land.trees: _draw_litter(canvas, cell, place, light)
		_draw_decor(canvas, cell, place, light)


# Under the feet of the trees, and what reaches out from there
func _draw_litter(canvas: Node2D, cell: Vector2i, place: Vector2, light: Color):
	for corner in CORNERS:
		var tile := LITTERS[absi(hash(cell)) % LITTERS.size()]
		var end := corner # The quarter of the tile that has its shade on the right sides
		if not _has_litter(cell, corner.y):
			var side := Vector2i(corner.x, 0)
			var goes_on_beside := _has_litter(cell + side, corner.y)
			tile = Shape.UPRIGHT if goes_on_beside else Shape.FULL
			for way: int in [-1, 1]:
				var next := Vector2i(0, way if way == corner.y else 0) # The next quarter that way may be in the same cell
				var shape := Shape.FULL
				if _has_litter(cell + next, -corner.y): shape = Shape.OUTER if goes_on_beside else Shape.ACROSS
				elif not goes_on_beside and _has_litter(cell + next + side, -corner.y): shape = Shape.INNER
				if shape == Shape.FULL: continue
				tile = shape
				end.y = way
			if tile == Shape.FULL: continue
		var part := Rect2((end + Vector2i.ONE) / 2 * HALF, Vector2(HALF, HALF))
		var target := Rect2(place + Vector2((corner + Vector2i.ONE) / 2 * HALF), part.size)
		canvas.draw_texture_rect_region(_land.trees, target, Rect2(LITTER + Vector2(tile * TILE, 0) + part.position, part.size), light)


# Whether the north (-1) or south (1) half of a cell is shaded. Only crowns hang over a forest's first row,
# and its first trees stand in the south of the second
func _has_litter(cell: Vector2i, half: int) -> bool:
	var level := _space.level_at(_inside(cell))
	if not _has_forest(cell, level) or not _has_forest(cell + Vector2i.UP, level): return false
	return half > 0 or _has_forest(cell + Vector2i.UP * 2, level)


func _draw_decor(canvas: Node2D, cell: Vector2i, place: Vector2, light: Color):
	var number := absi(hash(cell))
	if number % DECOR_CHANCE == 0: _draw_tile(canvas, DECOR[(number / DECOR_CHANCE) % DECOR.size()], place, light)
	elif number % DETAIL_CHANCE == 0: _draw_tile(canvas, DETAILS.position + Vector2i((number / DETAIL_CHANCE) % DETAILS.size.x, 0), place, light)


func _draw_bridge(canvas: Node2D, cell: Vector2i, place: Vector2):
	var is_along := _bridge_length(cell, Vector2i.DOWN) > _bridge_length(cell, Vector2i.RIGHT)
	var is_same := func(side: Vector2i) -> bool: return _space.bridge_height(cell + side) == _space.bridge_height(cell)
	_draw_shapes(canvas, BRIDGE_ALONG if is_along else BRIDGE_ACROSS, place, Color.WHITE, is_same)


func _bridge_length(cell: Vector2i, way: Vector2i) -> int:
	var length := 1
	for side: Vector2i in [way, -way]:
		var next := cell + side
		while _space.bridge_height(next) == _space.bridge_height(cell):
			length += 1
			next += side
	return length


# --- Tiles ---


# The shapes of all quarters, in the order of CORNERS. `is_same` gets the way to a neighbor and
# returns whether the ground goes on there
func _shapes(is_same: Callable) -> Array[Shape]:
	var north: bool = is_same.call(Vector2i.UP)
	var east: bool = is_same.call(Vector2i.RIGHT)
	var south: bool = is_same.call(Vector2i.DOWN)
	var west: bool = is_same.call(Vector2i.LEFT)
	var shapes: Array[Shape] = []
	for corner in CORNERS:
		var goes_on_beside := west if corner.x < 0 else east
		if not (north if corner.y < 0 else south): shapes.append(Shape.ACROSS if goes_on_beside else Shape.OUTER)
		elif not goes_on_beside: shapes.append(Shape.UPRIGHT)
		else: shapes.append(Shape.FULL if is_same.call(corner) else Shape.INNER)
	return shapes


# `tiles` is the first one of a set
func _draw_shapes(canvas: Node2D, tiles: Vector2i, place: Vector2, light: Color, is_same: Callable):
	var shapes := _shapes(is_same)
	if shapes.max() == Shape.FULL: _draw_tile(canvas, tiles, place, light)
	else: for i in CORNERS.size(): _draw_quarter(canvas, tiles + Vector2i(shapes[i], 0), CORNERS[i], place, light)


# The west and the east half of a tile, each from `ends` if nothing goes on there
func _draw_halves(canvas: Node2D, tile: Vector2i, ends: Vector2i, place: Vector2, light: Color, is_same: Callable):
	for x in 2:
		var goes_on: bool = is_same.call(Vector2i(x * 2 - 1, 0))
		_draw_part(canvas, tile if goes_on else ends, Rect2(x * HALF, 0, HALF, TILE), place, light)


func _draw_ledge_quarter(canvas: Node2D, tile: Vector2i, corner: Vector2i, place: Vector2, light: Color, shape: Shape):
	if shape not in [Shape.UPRIGHT, Shape.OUTER]:
		_draw_quarter(canvas, tile, corner, place, light)
		return
	var rows := LEDGE_CUT.size() - 1 if shape == Shape.OUTER else 0
	for i in rows: _draw_part(canvas, tile, _ledge_part(corner, LEDGE_CUT[i], i, 1), place, light)
	_draw_part(canvas, tile, _ledge_part(corner, LEDGE_CUT[-1], rows, HALF - rows), place, light)


# Rows of a quarter, counted from its corner
func _ledge_part(corner: Vector2i, missing: int, first: int, height: int) -> Rect2:
	return Rect2(missing if corner.x < 0 else HALF, first if corner.y < 0 else TILE - first - height, HALF - missing, height)


func _draw_quarter(canvas: Node2D, tile: Vector2i, corner: Vector2i, place: Vector2, light := Color.WHITE):
	_draw_part(canvas, tile, Rect2((corner + Vector2i.ONE) / 2 * HALF, Vector2(HALF, HALF)), place, light)


func _draw_tile(canvas: Node2D, tile: Vector2i, place: Vector2, light := Color.WHITE):
	_draw_part(canvas, tile, Rect2(0, 0, TILE, TILE), place, light)


func _draw_part(canvas: Node2D, tile: Vector2i, part: Rect2, place: Vector2, light: Color):
	canvas.draw_texture_rect_region(_land.art, Rect2(place + part.position, part.size), Rect2(Vector2(tile * TILE) + part.position, part.size), light)


func _pattern(tiles: Rect2i, cell: Vector2i) -> Vector2i:
	return tiles.position + Vector2i(posmod(cell.x, tiles.size.x), posmod(cell.y, tiles.size.y))


# The same tiles of the wall that stands at `cell`
func _wall_tiles(tiles: Rect2i, cell: Vector2i) -> Rect2i:
	var look := _look_at(cell)
	if not BUILT_WALLS.has(look): return tiles
	var row := BUILT_LOW_FRONT if tiles.position.y == LOW_FRONT.position.y else tiles.position.y - FIRST_WALL_ROW
	return Rect2i(tiles.position.x, BUILT_WALLS[look] + row, tiles.size.x, tiles.size.y)


func _light(level: int) -> Color:
	var light := Color.WHITE * (1.0 + LEVEL_LIGHT * level)
	light.a = 1.0
	return light


# --- Neighbors. Past the edge, everything goes on as it was ---


func _is_like(side: Vector2i, cell: Vector2i) -> bool:
	if _ground_beside(cell, side) != _space.ground_at(cell) or _level_beside(cell, side) != _space.level_at(cell): return false
	return _space.ground_at(cell) != Space.Ground.WALL or _look_at(_inside(cell + side)) == _look_at(cell) and _is_forest(_inside(cell + side)) == _is_forest(cell)


# Paths and paving run on under gates, stairs and bridges, and into each other
func _has_same_floor(side: Vector2i, cell: Vector2i) -> bool:
	var beside := _inside(cell + side)
	if _space.level_at(beside) != _space.level_at(cell): return false
	return _look_at(beside) == _look_at(cell) or BUILT_WALLS.has(_look_at(beside)) or _space.ground_at(beside) == Space.Ground.STAIRS or _space.bridge_height(beside) == _space.height_at(cell)


func _land_at(cell: Vector2i) -> LandLook:
	return _lands.get(cell, _own_land)


func _look_at(cell: Vector2i) -> Look:
	return _looks.get(cell, Look.NATURAL)


# Ice floats on water, so there is no shore between them
func _continues(side: Vector2i, cell: Vector2i) -> bool:
	if _is_like(side, cell): return true
	var pair: Array[Space.Ground] = [_space.ground_at(cell), _ground_beside(cell, side)]
	return Space.Ground.ICE in pair and Space.Ground.WATER in pair and _level_beside(cell, side) == _space.level_at(cell)


# Whether it is drawn with the moving water: water at level 0, and ice that touches it
func _is_afloat(cell: Vector2i) -> bool:
	if _space.level_at(cell) != 0: return false
	if _space.ground_at(cell) != Space.Ground.ICE: return _space.ground_at(cell) == Space.Ground.WATER
	for y in range(-1, 2):
		for x in range(-1, 2):
			if _ground_beside(cell, Vector2i(x, y)) == Space.Ground.WATER and _level_beside(cell, Vector2i(x, y)) == 0: return true
	return false


# Whether raised ground has no edge there
func _is_level_or_leads_on(side: Vector2i, cell: Vector2i) -> bool:
	if _level_beside(cell, side) >= _space.level_at(cell) or _space.bridge_height(cell + side) == _space.height_at(cell): return true
	return side.y > 0 and _ground_beside(cell, side) == Space.Ground.STAIRS


# Whether something higher stands to the north
func _is_shaded(cell: Vector2i) -> bool:
	if _space.ground_at(cell) == Space.Ground.WALL: return false
	var difference := _level_beside(cell, Vector2i.UP) - _space.level_at(cell)
	return difference > 0 or (difference == 0 and _ground_beside(cell, Vector2i.UP) == Space.Ground.WALL and not _is_forest(_inside(cell + Vector2i.UP)))


func _wall_part(cell: Vector2i) -> WallPart:
	if _space.ground_at(cell) != Space.Ground.WALL: return WallPart.NONE
	if not _wall_parts.has(cell):
		var part := WallPart.TOP if _is_like(Vector2i.DOWN * 2, cell) else WallPart.UPPER
		_wall_parts[cell] = part if _is_like(Vector2i.DOWN, cell) else WallPart.LOWER
	return _wall_parts[cell]


func _wall_part_beside(cell: Vector2i, side: Vector2i) -> WallPart:
	return _wall_part(_inside(cell + side)) if _is_like(side, cell) else WallPart.NONE


func _ground_beside(cell: Vector2i, side: Vector2i) -> Space.Ground:
	return _space.ground_at(_inside(cell + side))


func _level_beside(cell: Vector2i, side: Vector2i) -> int:
	return _space.level_at(_inside(cell + side))


func _inside(cell: Vector2i) -> Vector2i:
	return cell.clamp(Vector2i.ZERO, _size - Vector2i.ONE)
