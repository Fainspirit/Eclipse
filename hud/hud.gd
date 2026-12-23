class_name Hud extends Control

# On both sides of the world: one heart per health point and
# the golden scales on the left, the ready spells
# with their buttons on the right. Messages appear at the bottom of the world

const SIDE = preload("res://assets/art/ui/side.png") # The left one. Repeats downwards
const FULL_HEART = preload("res://assets/art/ui/heart_full.png")
const EMPTY_HEART = preload("res://assets/art/ui/heart_empty.png")
const HEART_SPACING = Vector2i(26, 24) # Pixels from one heart to the next
const HEARTS_PER_ROW = 3
const MARGIN = Vector2i(9, 14)
const MESSAGE_SECONDS = 4.0 # Placeholder

# Shown until the first update, so the scene also runs by itself
@export var health := 2
@export var maximum_health := 3
@export var spell_icons: Array[SpellIcon] = []
@export var scales_label: Label
@export var message_box: Control
@export var message_label: Label

var _message_left := 0.0


func _ready() -> void:
	texture_repeat = TEXTURE_REPEAT_ENABLED


func _process(delta: float) -> void:
	_message_left -= delta
	message_box.visible = _message_left > 0.0


func _draw() -> void:
	var side := Rect2(0, 0, SIDE.get_width(), size.y)
	draw_texture_rect(SIDE, side, true)
	draw_set_transform(Vector2(size.x, 0), 0.0, Vector2(-1, 1))
	draw_texture_rect(SIDE, side, true)
	draw_set_transform(Vector2.ZERO)
	for i in maximum_health:
		draw_texture(FULL_HEART if i < health else EMPTY_HEART, MARGIN + Vector2i(i % HEARTS_PER_ROW, i / HEARTS_PER_ROW) * HEART_SPACING)


func show_health(current: int, maximum: int):
	health = current
	maximum_health = maximum
	queue_redraw()


func show_scales(count: int):
	scales_label.text = str(count)


func show_spells(spells: Array[Spell]):
	for i in spell_icons.size(): spell_icons[i].spell = spells[i]


func show_message(text: String):
	message_label.text = text
	_message_left = MESSAGE_SECONDS
