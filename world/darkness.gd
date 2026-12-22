class_name Darkness extends Node2D

# Covers a space in black, except around bodies that glow

const BLOCK = 8 # Pixels
const COLOR = Color(0.02, 0.02, 0.06, 0.94)

var _space: Space


func _init(space: Space) -> void:
	_space = space
	z_index = 2


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	var lights: Array[Body] = _space.bodies.filter(func(body: Body) -> bool: return body.light_radius() > 0.0)
	for y in range(-Space.TILE, int(_space.size.y), BLOCK):
		for x in range(0, int(_space.size.x), BLOCK):
			if not _is_lit(Vector2(x, y) + Vector2(BLOCK, BLOCK) / 2, lights): draw_rect(Rect2(x, y, BLOCK, BLOCK), COLOR)


func _is_lit(point: Vector2, lights: Array[Body]) -> bool:
	for body in lights:
		var center := body.global_position - _space.global_position - Vector2(0, body.elevation)
		if point.distance_to(center) <= body.light_radius(): return true
	return false
