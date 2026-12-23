class_name Hud extends Control

# The health bar is at the top of the world. On both sides of it: the golden scales on the left,
# the ready spells with their buttons on the right. Messages appear at the bottom of the world

const SIDE = preload("res://assets/art/ui/side.png") # The left one. Repeats downwards
const BAR = preload("res://assets/art/ui/health_bar.png")
const BAR_FILL = preload("res://assets/art/ui/health_bar_fill.png")
const BAR_TOP = 4.0 # Pixels
const FILL_PLACE = Vector2(23, 14) # In the bar
const MARK_COLOR = Color(0.165, 0.102, 0.188) # Between health points
const FILL_SPEED = 3.0 # Health points per second, placeholder
const MESSAGE_SECONDS = 4.0 # Placeholder

# Shown until the first update, so the scene also runs by itself
@export var health := 2
@export var maximum_health := 3
@export var spell_icons: Array[SpellIcon] = []
@export var scales_label: Label
@export var message_box: Control
@export var message_label: Label

var _message_left := 0.0
var _shown_health := 0.0 # Follows the real health


func _ready() -> void:
	texture_repeat = TEXTURE_REPEAT_ENABLED
	_shown_health = health


func _process(delta: float) -> void:
	_message_left -= delta
	message_box.visible = _message_left > 0.0
	if _shown_health == health: return
	_shown_health = move_toward(_shown_health, health, FILL_SPEED * delta)
	queue_redraw()


func _draw() -> void:
	var side := Rect2(0, 0, SIDE.get_width(), size.y)
	draw_texture_rect(SIDE, side, true)
	draw_set_transform(Vector2(size.x, 0), 0.0, Vector2(-1, 1))
	draw_texture_rect(SIDE, side, true)
	draw_set_transform(Vector2.ZERO)
	_draw_health(Vector2(roundf((size.x - BAR.get_width()) / 2), BAR_TOP))


# With a mark between every two health points
func _draw_health(place: Vector2):
	draw_texture(BAR, place)
	var full := Vector2(BAR_FILL.get_size())
	var filled := Vector2(roundf(full.x * _shown_health / maximum_health), full.y)
	draw_texture_rect_region(BAR_FILL, Rect2(place + FILL_PLACE, filled), Rect2(Vector2.ZERO, filled))
	for i in range(1, maximum_health):
		draw_rect(Rect2(place + FILL_PLACE + Vector2(roundf(full.x * i / maximum_health) - 1.0, 0), Vector2(1, full.y)), MARK_COLOR)


func show_health(current: int, maximum: int):
	health = current
	if maximum != maximum_health: _shown_health = current
	maximum_health = maximum
	queue_redraw()


func show_scales(count: int):
	scales_label.text = str(count)


func show_spells(spells: Array[Spell]):
	for i in spell_icons.size(): spell_icons[i].spell = spells[i]


func show_message(text: String):
	message_label.text = text
	_message_left = MESSAGE_SECONDS
