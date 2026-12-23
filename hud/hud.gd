class_name Hud extends Control

# The bar above the world: one heart per health point and the ready spells. Messages appear
# at the bottom of the screen

const HEARTS = preload("res://assets/art/placeholder_heart.png") # Full, then empty
const HEART_SIZE = Vector2(16, 16)
const HEART_SPACING = 20 # Pixels from one heart to the next
const MARGIN = Vector2(12, 12)
const MESSAGE_SECONDS = 4.0 # Placeholder

# Shown until the first update, so the scene also runs by itself
@export var health := 2
@export var maximum_health := 3
@export var spell_icons: Array[SpellIcon] = []
@export var message_box: Control
@export var message_label: Label

var _message_left := 0.0


func _process(delta: float) -> void:
	_message_left -= delta
	message_box.visible = _message_left > 0.0


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UiColors.HUD_BACKGROUND)
	for i in maximum_health:
		var region := Rect2(Vector2(0.0 if i < health else HEART_SIZE.x, 0), HEART_SIZE)
		draw_texture_rect_region(HEARTS, Rect2(MARGIN + Vector2(i * HEART_SPACING, 0), HEART_SIZE), region)


func show_health(current: int, maximum: int):
	health = current
	maximum_health = maximum
	queue_redraw()


func show_spells(spells: Array[Spell]):
	for i in spell_icons.size(): spell_icons[i].spell = spells[i]


func show_message(text: String):
	message_label.text = text
	_message_left = MESSAGE_SECONDS
