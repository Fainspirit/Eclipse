class_name LandBlender extends RefCounted

# BOTH: used for random worlds and for drawn ones.
#
# Where two lands meet at the edge of a room, one of them reaches a few cells into the other room, up to a winding line,
# with some patches beyond. Only for looks; music and enemies still change at the edge

const DEEPEST = 6 # Cells
const PATCH_CHANCE = 7 # One in this many cells along the edge
const PATCH_WAYS = Vector2i(2, 5) # How far beyond the line patches lie
const PATCH = Vector2i(2, 2)
const STAYS: Array[Space.Ground] = [Space.Ground.WATER, Space.Ground.PIT, Space.Ground.ICE, Space.Ground.PUDDLE, Space.Ground.STAIRS] # Drawn in one piece


static func blend(rooms: Array[RoomBlueprint]):
	var looks: Dictionary[Texture2D, LandLook] = {} # One for each, so cells can compare them
	var outside := rooms.filter(func(room: RoomBlueprint) -> bool: return room.is_outside and not room.is_dark)
	for i in outside.size():
		for other in range(i + 1, outside.size()): _blend_pair(outside[i], outside[other], looks)


static func _blend_pair(one: RoomBlueprint, other: RoomBlueprint, looks: Dictionary[Texture2D, LandLook]):
	if one.art == other.art: return
	for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		var from := one # Reaches into the other
		var into := other
		var area := Rect2i(_corner(into), into.size)
		var beside := Rect2i(_corner(from) - side, from.size) # Overlaps by one row where they touch
		var edge := area.intersection(beside)
		if not edge.has_area() or (edge.size.x if side.x else edge.size.y) != 1 or area.intersects(Rect2i(_corner(from), from.size)): continue
		var random := GeneratorRandom.new(absi(edge.position.x * 7919 + edge.position.y * 104729))
		if not looks.has(from.art): looks[from.art] = LandLook.new(from.art, from.trees, from.prints)
		_reach(into, Rect2i(edge.position - area.position, edge.size), -side, looks[from.art], random)


# `edge` is in cells of the room, and `way` leads into it
static func _reach(room: RoomBlueprint, edge: Rect2i, way: Vector2i, look: LandLook, random: GeneratorRandom):
	var along := Vector2i(absi(way.y), absi(way.x))
	var length := edge.size.x if way.y else edge.size.y
	var depth := 2 + random.below(3)
	for i in length:
		if random.below(3) > 0: depth = clampi(depth + random.below(3) - 1, 2, DEEPEST)
		var deep := mini(depth, 1 + mini(i, length - 1 - i)) # Less at the ends, where other rooms begin
		var start := edge.position + along * i
		for step in deep: _change(room, start + way * step, look)
		if random.below(PATCH_CHANCE) > 0 or deep < depth: continue
		var corner := start + way * (deep + random.between(PATCH_WAYS.x, PATCH_WAYS.y))
		for y in PATCH.y: for x in PATCH.x: _change(room, corner + Vector2i(x, y), look)


static func _change(room: RoomBlueprint, cell: Vector2i, look: LandLook):
	if not room.ground.has(cell) or room.ground[cell] in STAYS or room.lands.has(cell): return
	if room.levels.get(cell, 0) == 0: room.lands[cell] = look # A ledge ends a land by itself


static func _corner(room: RoomBlueprint) -> Vector2i:
	return Vector2i(room.position / Space.TILE)
