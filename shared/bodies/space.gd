class_name Space extends Node2D

# Ground with heights, and the bodies on it. Positions are where something touches the ground;
# heights are a separate number, in pixels, and only move the picture up. Works without any
# visuals

signal ground_changed(cell: Vector2i)
signal splashed(body: Body) # Falling into water, or struggling in it
signal touched_ground(cell: Vector2i, element: Element.Kind) # For what lies in the floor

enum Ground { FLOOR, WALL, WATER, PIT, WEAK, PUDDLE, ICE, STAIRS } # Stairs go up to the north

signal way_back_wanted(body: Body) # To where it came into the area. Whoever knows the way there listens

const TILE = 32 # Pixels, also the height of one level
const HIGHEST_LEVEL = 4
const STEP = 8.0 # Height differences up to this many pixels don't block or drop anyone
const NO_BRIDGE = -1
const HANGS_BELOW = 16.0 # Pixels pictures can reach below the feet
const FAR_AWAY = 1e9 # Pixels
const BRIDGE_SORTING = 15.0 # Pixels further north than its height says, where y-sorting puts a bridge
const ICE_SECONDS = 8.0 # Until frozen water melts, placeholder

@export var size := Vector2(640, 320) # Pixels
@export var is_cold := false # Its ice freezes again a while after fire melted it

var bodies: Array[Body] = []

var _ground: Dictionary[Vector2i, Ground] = {}
var _levels: Dictionary[Vector2i, int] = {}
var _bridges: Dictionary[Vector2i, int] = {}
var _vine_bridges: Dictionary[Vector2i, bool] = {} # Bridges that burn
var _vines: Dictionary[Vector2i, bool] = {} # Cliffs that can be climbed
var _warm: Dictionary[Vector2i, bool] = {} # Water that never freezes
var _changes: Dictionary[Vector2i, GroundChange] = {} # The latest temporary one of each cell
var _timers: Array[SpaceTimer] = []


func _physics_process(delta: float) -> void:
	for timer in _timers.duplicate():
		timer.seconds_left -= delta
		if timer.seconds_left > 0.0: continue
		_timers.erase(timer)
		timer.action.call()


func bounds() -> Rect2:
	return Rect2(global_position, size)


# --- Bodies ---


# Puts a body in this space, at a height or on the highest surface there
func admit(body: Body, elevation := INF):
	if is_instance_valid(body.space): body.space.bodies.erase(body)
	body.space = self
	bodies.append(body)
	if not body.is_inside_tree(): add_child(body)
	if elevation == INF: elevation = surface_under(body, body.bounds(), INF).height
	body.teleport(body.global_position, elevation)


# Bodies touching a box, from one height to another. Not what is carried, buried or sinking
func bodies_in(area: Rect2, bottom: float, top: float, except: Body = null) -> Array[Body]:
	var found: Array[Body] = []
	for body in bodies:
		if body == except or body.is_queued_for_deletion() or body.is_carried() or body.is_under(): continue
		if body.elevation < top and body.top() > bottom and body.bounds().intersects(area): found.append(body)
	return found


func bodies_buried_at(cell: Vector2i) -> Array[Body]:
	return bodies.filter(func(body: Body) -> bool: return body.is_buried and cell_at(body.global_position) == cell)


# The highest thing that can be stood on from a height
func surface_under(body: Body, area: Rect2, from_height: float) -> Surface:
	var best := Surface.new(-INF)
	for cell in cells_in(area):
		var ground_top := _top_of(cell, area)
		if ground_top <= from_height + STEP and ground_top > best.height and ground_top != INF:
			best = Surface.new(ground_top)
		var bridge := bridge_height(cell)
		if bridge <= from_height + STEP and bridge > best.height: best = Surface.new(bridge)
	for other in bodies:
		if other == body or not other.is_solid() or not other.can_hold(body) or not other.bounds().intersects(area): continue
		if other.top() <= from_height + STEP and other.top() > best.height:
			best = Surface.new(other.top(), other)
	if best.height == -INF: best.height = from_height # Inside something: stay
	return best


# Bodies that already overlap don't block each other, so nobody gets stuck
func is_blocked(body: Body, area: Rect2, height: float) -> bool:
	if not body.can_leave_room and not bounds().encloses(area): return true
	for cell in cells_in(area):
		if _top_of(cell, area) > height + STEP: return true
		var bridge := bridge_height(cell)
		if bridge > height + STEP and bridge < height + body.tallness: return true
	var here := body.bounds() if body.is_inside_tree() else Rect2()
	for other in bodies:
		if other == body or not other.is_solid() or not other.bounds().intersects(area): continue
		if other.top() <= height + STEP or other.elevation >= height + body.tallness: continue
		if not other.bounds().intersects(here) or other.elevation >= body.top(): return true
	return false


# --- Ground ---


func cell_at(point: Vector2) -> Vector2i:
	return Vector2i(((point - global_position) / TILE).floor())


func center_of(cell: Vector2i) -> Vector2:
	return global_position + (Vector2(cell) + Vector2(0.5, 0.5)) * TILE


func cells_in(area: Rect2) -> Array[Vector2i]:
	var first := cell_at(area.position)
	var last := cell_at(area.end - Vector2(0.02, 0.02)) # Less would be lost far away from the origin
	var cells: Array[Vector2i] = []
	for y in range(first.y, last.y + 1):
		for x in range(first.x, last.x + 1): cells.append(Vector2i(x, y))
	return cells


func has_cell(cell: Vector2i) -> bool:
	return Rect2i(Vector2i.ZERO, Vector2i(size / TILE)).has_point(cell)


func ground_at(cell: Vector2i) -> Ground:
	return _ground.get(cell, Ground.FLOOR)


func level_at(cell: Vector2i) -> int:
	return _levels.get(cell, 0)


func height_at(cell: Vector2i) -> float:
	return level_at(cell) * float(TILE)


# -INF without a bridge
func bridge_height(cell: Vector2i) -> float:
	return _bridges[cell] * float(TILE) if _bridges.has(cell) else -INF


# Where y-sorting puts the lowest bridge over a body, from the top of the space. INF without one
func bridge_sorting_over(body: Body) -> float:
	var row := cell_at(body.global_position).y
	var lowest := INF
	for cell in cells_in(body.bounds()):
		if cell.y == row and bridge_height(cell) > body.elevation + STEP: lowest = minf(lowest, row * TILE + bridge_height(cell) - BRIDGE_SORTING)
	return lowest


# Global x position of the closest edge of higher ground in the body's row, up to a distance to
# one side. Far away without any
func higher_ground_beside(body: Body, distance: float) -> float:
	var side := 1 if distance > 0.0 else -1
	var cell := cell_at(body.global_position)
	var end := cell_at(body.global_position + Vector2(distance, 0))
	while cell.x != end.x:
		cell.x += side
		if height_at(cell) > body.elevation + STEP: return global_position.x + (cell.x + (0 if side > 0 else 1)) * TILE
	return side * FAR_AWAY


# Where y-sorting puts a row of raised ground, from the top of the space
static func ground_sorting(row: int, level: int) -> float:
	return (row + level - 1) * TILE


# Where y-sorting puts something standing in a row, from the top of the space
static func standing_sorting(row: int, level: int) -> float:
	return (row + level + 0.5) * TILE


# Where y-sorting puts the raised ground further south that hides some of a body. INF without any
func ground_sorting_over(body: Body) -> float:
	var row := cell_at(body.global_position).y
	var bottom := body.global_position.y - global_position.y - body.elevation + HANGS_BELOW # As seen
	var lowest := INF
	for cell in cells_in(body.bounds()):
		for next in range(row + 1, row + HIGHEST_LEVEL + 1):
			var level := level_at(Vector2i(cell.x, next))
			if level * TILE > body.elevation + 1.0 and (next - level) * TILE < bottom: lowest = minf(lowest, ground_sorting(next, level))
	return lowest


func bridged_cells() -> Array[Vector2i]:
	return _bridges.keys()


func cells_with(ground: Ground) -> Array[Vector2i]:
	return _ground.keys().filter(func(cell: Vector2i) -> bool: return _ground[cell] == ground)


# Whether someone can be put back there later: no weak floors, burning bridges or ground that
# only a spell made
func is_safe(cell: Vector2i, height: float) -> bool:
	if bridge_height(cell) == height: return not _vine_bridges.has(cell)
	return lasting_ground(cell) == Ground.FLOOR and height_at(cell) == height


func can_climb(cell: Vector2i) -> bool:
	return _vines.has(cell)


func set_ground(cell: Vector2i, ground: Ground):
	_changes.erase(cell)
	_ground[cell] = ground
	ground_changed.emit(cell)


# Lifts whatever stands there
func set_level(cell: Vector2i, level: int):
	var before := height_at(cell)
	_levels[cell] = level
	var after := height_at(cell)
	for body in bodies:
		if after <= before or cell not in cells_in(body.bounds()): continue
		if body.elevation >= before - STEP and body.elevation < after: body.elevation = after
	ground_changed.emit(cell)


func set_bridge(cell: Vector2i, level: int, is_vine := false):
	_bridges.erase(cell)
	_vine_bridges.erase(cell)
	if level != NO_BRIDGE: _bridges[cell] = level
	if is_vine: _vine_bridges[cell] = true
	ground_changed.emit(cell)


func set_vine(cell: Vector2i, is_there: bool):
	if is_there: _vines[cell] = true
	else: _vines.erase(cell)
	ground_changed.emit(cell)


# Water in which ice melts at once, also what is there now
func set_warm(cell: Vector2i, is_warm: bool):
	if is_warm: _warm[cell] = true
	else: _warm.erase(cell)
	if is_warm and ground_at(cell) == Ground.ICE: set_ground(cell, lasting_ground(cell) if _changes.has(cell) else Ground.WATER)


# Changes the ground until the returned function is called or the time is up (0: never).
# Changing it again before that makes only the last change count
func change_ground(cell: Vector2i, ground: Ground, seconds := 0.0) -> Callable:
	var lasting := lasting_ground(cell)
	set_ground(cell, ground)
	var change := GroundChange.new(lasting)
	_changes[cell] = change
	var undo := func(): if _changes.get(cell) == change: set_ground(cell, lasting)
	if seconds > 0.0: after(seconds, undo)
	return undo


func after(seconds: float, action: Callable):
	_timers.append(SpaceTimer.new(seconds, action))


func touch_ground(cell: Vector2i, element: Element.Kind):
	touched_ground.emit(cell, element)
	match element:
		Element.Kind.FIRE:
			if ground_at(cell) == Ground.ICE:
				if _changes.has(cell): set_ground(cell, lasting_ground(cell))
				elif is_cold: change_ground(cell, Ground.WATER, ICE_SECONDS)
				else: set_ground(cell, Ground.WATER)
			_wither(cell)
		Element.Kind.DECAY: _wither(cell)
		Element.Kind.COLD:
			if ground_at(cell) in [Ground.WATER, Ground.PUDDLE] and not _warm.has(cell): change_ground(cell, Ground.ICE, ICE_SECONDS)
		Element.Kind.GROWTH:
			for body in bodies_buried_at(cell): body.touch(element)
		Element.Kind.QUAKE, Element.Kind.BLAST:
			if ground_at(cell) == Ground.WEAK: set_ground(cell, Ground.PIT)


# Without temporary changes
func lasting_ground(cell: Vector2i) -> Ground:
	return _changes[cell].before if _changes.has(cell) else ground_at(cell)


func _wither(cell: Vector2i):
	if can_climb(cell): set_vine(cell, false)
	if _vine_bridges.has(cell): set_bridge(cell, NO_BRIDGE)


# Whether a body's height is that of the stairs under its north edge
func is_on_stairs(body: Body) -> bool:
	var area := body.bounds()
	var cell := cell_at(Vector2(body.global_position.x, area.position.y))
	return body.is_grounded and ground_at(cell) == Ground.STAIRS and absf(_top_of(cell, area) - body.elevation) <= STEP


func _top_of(cell: Vector2i, area: Rect2) -> float:
	match ground_at(cell):
		Ground.WALL: return INF
		Ground.STAIRS:
			var south := global_position.y + (cell.y + 1) * TILE
			return height_at(cell) + clampf(south - area.position.y, 0.0, TILE)
	return height_at(cell)


class GroundChange:
	var before: Ground


	func _init(ground_before: Ground) -> void:
		before = ground_before


class SpaceTimer:
	var seconds_left: float
	var action: Callable


	func _init(seconds: float, timer_action: Callable) -> void:
		seconds_left = seconds
		action = timer_action
