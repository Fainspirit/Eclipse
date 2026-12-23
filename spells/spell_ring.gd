class_name SpellRing extends Node2D

# A ring that grows and fades, or closes in, to show how far a spell reaches

const SECONDS = 0.3 # Placeholder

var _color: Color
var _radius: float
var _closes_in := false
var _age := 0.0


static func show_at(space: Space, point: Vector2, elevation: float, color: Color, radius: float, closes_in := false):
	var ring := SpellRing.new()
	ring._color = color
	ring._radius = radius
	ring._closes_in = closes_in
	ring.position = point - space.global_position - Vector2(0, elevation + 8.0)
	ring.z_index = 1
	space.add_child(ring)


func _process(delta: float) -> void:
	_age += delta
	if _age >= SECONDS: queue_free()
	queue_redraw()


func _draw() -> void:
	var progress := minf(_age / SECONDS, 1.0)
	draw_arc(Vector2.ZERO, _radius * (1.0 - progress if _closes_in else progress) + 1.0, 0.0, TAU, 32, Color(_color, 1.0 - progress), 4.0)
