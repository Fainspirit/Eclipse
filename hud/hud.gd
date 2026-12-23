class_name Hud extends Control

# The bar above the world: one heart per health point and the ready spells. Messages appear
# at the bottom of the screen

const BAR = preload("res://assets/art/ui/bar.png") # Repeats sideways
const FULL_HEART = preload("res://assets/art/ui/heart_full.png")
const EMPTY_HEART = preload("res://assets/art/ui/heart_empty.png")
const HEART_SPACING = 23 # Pixels from one heart to the next
const MARGIN = Vector2(12, 9)
const MESSAGE_SECONDS = 4.0 # Placeholder

# Shown until the first update, so the scene also runs by itself
@export var health := 2
@export var maximum_health := 3
@export var spell_icons: Array[SpellIcon] = []
@export var message_box: Control
@export var message_label: Label

var _message_left := 0.0


func _ready() -> void:
	texture_repeat = TEXTURE_REPEAT_ENABLED


func _process(delta: float) -> void:
	_message_left -= delta
	message_box.visible = _message_left > 0.0


func _draw() -> void:
	draw_texture_rect(BAR, Rect2(Vector2.ZERO, size), true)
	for i in maximum_health:
		draw_texture(FULL_HEART if i < health else EMPTY_HEART, MARGIN + Vector2(i * HEART_SPACING, 0))


func show_health(current: int, maximum: int):
	health = current
	maximum_health = maximum
	queue_redraw()


func show_spells(spells: Array[Spell]):
	for i in spell_icons.size(): spell_icons[i].spell = spells[i]


func show_message(text: String):
	message_label.text = text
	_message_left = MESSAGE_SECONDS
