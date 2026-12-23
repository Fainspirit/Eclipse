class_name Hud extends Control

# The health bar is at the top left of the world, longer the more health there can be. On both sides of it: the golden scales on the left,
# the ready spells with their buttons on the right. Messages appear at the bottom of the world

const SIDE = preload("res://assets/art/ui/side.png") # The left one. Repeats downwards
const BAR_END = preload("res://assets/art/ui/health_bar_end.png") # The left one
const BAR_MIDDLE = preload("res://assets/art/ui/health_bar_middle.png") # As wide as a health point
const BAR_FILL = preload("res://assets/art/ui/health_bar_fill.png")
const BAR_PLACE = Vector2(99, 3)
const FILL_TOP = 14.0 # In the bar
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
	_draw_health()


# With a mark between every two health points
func _draw_health():
	var part := float(BAR_MIDDLE.get_width())
	var start := BAR_PLACE + Vector2(BAR_END.get_width(), 0)
	var length := part * maximum_health
	draw_texture(BAR_END, BAR_PLACE)
	draw_texture_rect(BAR_MIDDLE, Rect2(start, Vector2(length, BAR_MIDDLE.get_height())), true)
	draw_set_transform(start + Vector2(length + BAR_END.get_width(), 0), 0.0, Vector2(-1, 1))
	draw_texture(BAR_END, Vector2.ZERO)
	draw_set_transform(Vector2.ZERO)
	start.y += FILL_TOP
	draw_texture_rect(BAR_FILL, Rect2(start, Vector2(roundf(part * _shown_health), BAR_FILL.get_height())), true)
	for i in range(1, maximum_health): draw_rect(Rect2(start + Vector2(part * i - 1.0, 0), Vector2(1, BAR_FILL.get_height())), MARK_COLOR)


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
