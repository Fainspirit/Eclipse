extends Control
## The bar above the world: one heart per health point.

const HEART := preload("res://assets/art/placeholder_heart.png") # full, empty

@export var health: Health

func _ready() -> void:
	health.changed.connect(func(_current: int, _maximum: int) -> void: queue_redraw())

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("1a1c2c"))
	for i in health.maximum:
		var region := Rect2(0 if i < health.current else 8, 0, 8, 8)
		draw_texture_rect_region(HEART, Rect2(6 + i * 10, 6, 8, 8), region)
