class_name Darkness extends Node2D

# Covers a space in black, except around bodies that glow

const BLOCK = 16 # Pixels
const COLOR = Color(0.02, 0.02, 0.06, 0.94)

var _space: Space


func _init(space: Space) -> void:
	_space = space
	z_index = 2


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var lights: Array[Body] = _space.bodies.filter(func(body: Body) -> bool: return body.light_radius() > 0.0)
	var seen := (get_global_transform_with_canvas().affine_inverse() * get_viewport_rect()).grow(BLOCK)
	seen = seen.intersection(Rect2(0, -Space.TILE, _space.size.x, _space.size.y + Space.TILE))
	for y in range(snappedi(int(seen.position.y), BLOCK), int(seen.end.y), BLOCK):
		for x in range(snappedi(int(seen.position.x), BLOCK), int(seen.end.x), BLOCK):
			if not _is_lit(Vector2(x, y) + Vector2(BLOCK, BLOCK) / 2, lights): draw_rect(Rect2(x, y, BLOCK, BLOCK), COLOR)


func _is_lit(point: Vector2, lights: Array[Body]) -> bool:
	for body in lights:
		var center := body.global_position - _space.global_position - Vector2(0, body.elevation)
		if point.distance_to(center) <= body.light_radius(): return true
	return false
