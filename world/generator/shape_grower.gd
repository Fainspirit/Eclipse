class_name ShapeGrower extends RefCounted

# RANDOM generation: makes or shuffles worlds, for the randomizer and multiworlds.
#
# Grows uneven shapes for ponds, pits, rocks and hills, as drawings for `RoomBlueprint.draw`: rows of text with a symbol
# where the shape is and a space elsewhere. What touches a wall is flush with it

const THINNEST = 2 # Cells everywhere. Less looks cut off
const LOBES = Vector2i(5, 8) # Fewest and most, placeholder


# `flush`: the side that lies against a wall, or zero. `deepest`: how tall every part has to be at least
static func grow(size: Vector2i, symbol: String, random: GeneratorRandom, flush := Vector2i.ZERO, deepest := THINNEST) -> PackedStringArray:
	var cells: Dictionary[Vector2i, bool] = {}
	var least := Vector2i(THINNEST, deepest).min(size)
	var most := (size * 3 / 5).max(least)
	var last := Rect2i((size - most) / 2, most) # The heart of it
	_fill(cells, last, size, flush)
	for i in random.between(LOBES.x, LOBES.y): # Each reaches over the edge of the one before, or of the heart
		var lobe := Vector2i(random.between(least.x, most.x), random.between(least.y, most.y))
		var from := last.position - lobe + Vector2i.ONE
		var spread := last.size + lobe - Vector2i.ONE
		var corner := from + Vector2i(random.below(spread.x), random.below(spread.y))
		var next := Rect2i(corner.clamp(Vector2i.ZERO, size - lobe), lobe)
		_fill(cells, next, size, flush)
		last = next if random.below(2) == 0 else Rect2i((size - most) / 2, most)
	var rows: PackedStringArray
	for y in size.y:
		var row := ""
		for x in size.x: row += symbol if cells.has(Vector2i(x, y)) else RoomBlueprint.NOTHING
		rows.append(row)
	return rows


# What is next to a wall goes on to it
static func _fill(cells: Dictionary[Vector2i, bool], area: Rect2i, size: Vector2i, flush: Vector2i):
	if flush == Vector2i.UP: area = area.merge(Rect2i(area.position.x, 0, area.size.x, 1))
	elif flush == Vector2i.LEFT: area = area.merge(Rect2i(0, area.position.y, 1, area.size.y))
	elif flush == Vector2i.RIGHT: area = area.merge(Rect2i(size.x - 1, area.position.y, 1, area.size.y))
	for y in range(area.position.y, area.end.y): for x in range(area.position.x, area.end.x): cells[Vector2i(x, y)] = true
