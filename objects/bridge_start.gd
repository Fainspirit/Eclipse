extends Seed

# The broken or half-grown start of a bridge, in the first cell of a gap. Grow finishes it, the way
# it points, to ground of the same height. It never moves

const LONGEST = 6 # Tiles, placeholder

@export var way := Vector2i.DOWN # One of the four ways, in cells

var _cells: Array[Vector2i] = []


func _decide(delta: float):
	super(delta)
	if visual: visual.show_facing(Vector2(way))


func _grow() -> bool:
	_cells = _gap()
	for cell in _cells: space.set_bridge(cell, _level(), true)
	return not _cells.is_empty()


func _is_growth_there() -> bool:
	return _cells.all(func(cell: Vector2i) -> bool: return space.bridge_height(cell) == _level() * Space.TILE)


func _wither():
	for cell in _cells: space.set_bridge(cell, Space.NO_BRIDGE)


# Its own cell and the rest of the gap. Empty when there is nothing to reach behind it
func _gap() -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var cell := space.cell_at(global_position)
	# Its own cell lies over the gap, or over ice on it
	if space.ground_at(cell) not in [Space.Ground.WATER, Space.Ground.PIT, Space.Ground.ICE]: return []
	while cells.size() <= LONGEST:
		if not space.has_cell(cell) or space.ground_at(cell) == Space.Ground.WALL or space.level_at(cell) > _level(): return []
		if space.bridge_height(cell) != -INF or _is_something_at(cell): return []
		var is_hole := space.ground_at(cell) in [Space.Ground.WATER, Space.Ground.PIT]
		if not is_hole and space.level_at(cell) == _level() and not cells.is_empty(): return cells
		cells.append(cell)
		cell += way
	return []


# A bridge doesn't grow through things
func _is_something_at(cell: Vector2i) -> bool:
	return space.bodies.any(func(body: Body) -> bool: return body.is_fixed and body.is_solid() and space.cell_at(body.global_position) == cell)


func _level() -> int:
	return roundi(elevation / Space.TILE)


func can_be_lifted() -> bool:
	return false
