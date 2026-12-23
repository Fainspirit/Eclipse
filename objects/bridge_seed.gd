extends Seed

# Grows a bridge over the narrowest gap beside it, to ground of the same height

const LONGEST = 6 # Tiles, placeholder
const WAYS: Array[Vector2i] = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

var _cells: Array[Vector2i] = []


func _grow() -> bool:
	_cells = []
	for way in WAYS:
		var gap := _gap_towards(way)
		if gap and (not _cells or gap.size() < _cells.size()): _cells = gap
	for cell in _cells: space.set_bridge(cell, _level(), true)
	return not _cells.is_empty()


func _is_growth_there() -> bool:
	return _cells.all(func(cell: Vector2i) -> bool: return space.bridge_height(cell) == _level() * Space.TILE)


func _wither():
	for cell in _cells: space.set_bridge(cell, Space.NO_BRIDGE)


# Empty when there is none, or nothing to reach behind it
func _gap_towards(way: Vector2i) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	var cell := space.cell_at(global_position) + way
	while cells.size() <= LONGEST:
		if not space.has_cell(cell) or space.ground_at(cell) == Space.Ground.WALL or space.level_at(cell) > _level(): return []
		if space.bridge_height(cell) != -INF: return []
		var is_hole := space.ground_at(cell) in [Space.Ground.WATER, Space.Ground.PIT]
		if not is_hole and space.level_at(cell) == _level(): return cells
		cells.append(cell)
		cell += way
	return []


func _level() -> int:
	return roundi(elevation / Space.TILE)
