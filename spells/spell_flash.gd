class_name SpellFlash extends Node2D

# A ring that grows and fades, so every spell shows where it worked

const SECONDS = 0.3 # Placeholder
const SMALL_RADIUS = 20.0 # Pixels

var _color: Color
var _radius: float
var _age := 0.0


static func show_at(space: Space, point: Vector2, elevation: float, color: Color, radius := SMALL_RADIUS):
	var flash := SpellFlash.new()
	flash._color = color
	flash._radius = radius
	flash.position = point - space.global_position - Vector2(0, elevation + 8.0)
	flash.z_index = 1
	space.add_child(flash)


func _process(delta: float) -> void:
	_age += delta
	if _age >= SECONDS: queue_free()
	queue_redraw()


func _draw() -> void:
	var progress := minf(_age / SECONDS, 1.0)
	draw_arc(Vector2.ZERO, _radius * progress + 1.0, 0.0, TAU, 32, Color(_color, 1.0 - progress), 4.0)
