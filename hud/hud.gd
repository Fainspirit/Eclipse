class_name Hud extends Control

# The bar above the world: one heart per health point

const HEARTS = preload("res://assets/art/placeholder_heart.png") # Full, then empty
const HEART_SIZE = Vector2(8, 8)
const HEART_SPACING = 10 # Pixels from one heart to the next
const MARGIN = Vector2(6, 6)

# Shown until the first update, so the scene also runs by itself
@export var health := 2
@export var maximum_health := 3


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UiColors.HUD_BACKGROUND)
	for i in maximum_health:
		var region := Rect2(Vector2(0.0 if i < health else HEART_SIZE.x, 0), HEART_SIZE)
		draw_texture_rect_region(HEARTS, Rect2(MARGIN + Vector2(i * HEART_SPACING, 0), HEART_SIZE), region)


func show_health(current: int, maximum: int):
	health = current
	maximum_health = maximum
	queue_redraw()
