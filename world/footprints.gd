class_name Footprints extends Node2D

# Prints that whoever walks leaves in snow, sand and mud. Only for looks: they fade, and go when she leaves the room

const KINDS: Dictionary[StringName, Dictionary] = {
	&"snow": {"color": Color(0.3, 0.42, 0.64, 0.75), "seconds": 14.0},
	&"sand": {"color": Color(0.52, 0.33, 0.16, 0.38), "seconds": 7.0},
	&"mud": {"color": Color(0.12, 0.13, 0.1, 0.5), "seconds": 9.0},
} # Placeholders
const MOST = 400 # Prints at once. The oldest go first
const STRIDE = 13.0 # Pixels between two prints of someone as wide as she is
const USUAL_WIDTH = 20.0 # Pixels of a footprint in `Body.footprint` that this stride is for
const TOO_FAR = 48.0 # Pixels in a tick: it didn't walk there
const SIDE = 3.0 # Pixels from the middle of the way
const FADING = 0.4 # Last part of its time in which it fades

var _room: Room
var _prints: Array[Print] = [] # Oldest first
var _walkers: Dictionary[int, Walker] = {} # By the body's instance id
var _canvases: Dictionary[float, Node2D] = {} # By where y-sorting puts them. The ground at level 0 has one for all


class Print:
	var place: Vector2 # In the room, as seen
	var angle: float
	var size: float # 1 for hers
	var kind: StringName
	var left: float # Seconds
	var canvas: Node2D


class Walker:
	var place: Vector2
	var walked := 0.0
	var is_left := false


func _init(room: Room) -> void:
	_room = room
	y_sort_enabled = true


func _physics_process(delta: float) -> void:
	for body in _room.bodies: if body is Actor or body is Animal: _follow(body)
	for id: int in _walkers.keys(): if not is_instance_id_valid(id): _walkers.erase(id)
	if _prints.is_empty(): return
	for mark in _prints: mark.left -= delta
	_prints = _prints.filter(func(mark: Print) -> bool: return mark.left > 0.0)
	for canvas: Node2D in _canvases.values(): canvas.queue_redraw()


func count() -> int:
	return _prints.size()


func clear():
	_prints.clear()
	_walkers.clear()
	for canvas: Node2D in _canvases.values(): canvas.queue_redraw()


func _follow(body: Body):
	var id := body.get_instance_id()
	var walker: Walker = _walkers.get(id)
	if not walker:
		walker = Walker.new()
		walker.place = body.global_position
		_walkers[id] = walker
	var way := body.global_position - walker.place
	var size := clampf(body.footprint.x / USUAL_WIDTH, 0.6, 2.2)
	if way.length() > TOO_FAR or not _leaves_prints(body):
		walker.place = body.global_position
		return
	if way.length() < STRIDE * size: return
	walker.place = body.global_position
	walker.is_left = not walker.is_left
	var kind := _room.prints_at(_room.cell_at(body.global_position))
	if kind: _add(body, way.normalized(), size, kind, -1.0 if walker.is_left else 1.0)


# Nobody who flies, swims, rolls through the air or is under the ground
func _leaves_prints(body: Body) -> bool:
	if not body.visible or body.is_buried or not body.is_grounded or body.is_carried() or body.is_sinking(): return false
	return absf(body.elevation - _room.height_at(_room.cell_at(body.global_position))) < 1.0


func _add(body: Body, way: Vector2, size: float, kind: StringName, side: float):
	var cell := _room.cell_at(body.global_position)
	var mark := Print.new()
	mark.place = body.global_position - _room.global_position + way.orthogonal() * SIDE * size * side - Vector2(0, body.elevation)
	mark.angle = way.angle()
	mark.size = size
	mark.kind = kind
	mark.left = KINDS[kind].seconds
	mark.canvas = _canvas_for(cell.y, _room.level_at(cell))
	_prints.append(mark)
	if _prints.size() > MOST: _prints.pop_front()


func _canvas_for(row: int, level: int) -> Node2D:
	var sorting := 0.5 if level == 0 else Space.ground_sorting(row, level) + 0.05 # Right over the ground
	if _canvases.has(sorting): return _canvases[sorting]
	var canvas := Node2D.new()
	canvas.position.y = sorting
	if level == 0: canvas.z_index = -1
	canvas.draw.connect(_draw_prints.bind(canvas))
	add_child(canvas)
	_canvases[sorting] = canvas
	return canvas


func _draw_prints(canvas: Node2D):
	for mark in _prints:
		if mark.canvas != canvas: continue
		var color: Color = KINDS[mark.kind].color
		color.a *= minf(1.0, mark.left / (KINDS[mark.kind].seconds * FADING))
		canvas.draw_set_transform(mark.place.round() - canvas.position, mark.angle)
		canvas.draw_rect(Rect2(-2.5 * mark.size, -1.0 * mark.size, 4.0 * mark.size, 2.0 * mark.size), color)
		canvas.draw_rect(Rect2(1.5 * mark.size, -1.5 * mark.size, 1.5 * mark.size, 3.0 * mark.size), color) # Toes
