class_name Hud extends Control

# Floats over the world. At the top left the health bar, longer the more health there can be, with a smaller
# mana bar and the golden scales below it. At the top right the ready spells with their buttons. Messages appear at the bottom

signal spell_clicked(slot: int)

const BAR_END = preload("res://assets/art/ui/health_bar_end.png") # The left one
const BAR_MIDDLE = preload("res://assets/art/ui/health_bar_middle.png") # As wide as a health point
const TITLE_FONT = preload("res://assets/fonts/title_outlined.fnt")
const BAR_FILL = preload("res://assets/art/ui/health_bar_fill.png")
const KEYS = {Reward.SMALL_KEY: preload("res://assets/art/ui/small_key.png"), Reward.BIG_KEY: preload("res://assets/art/ui/big_key.png")}
const KEYS_PLACE = Vector2(8, 70)
const BAR_PLACE = Vector2(5, 3)
const FILL_TOP = 14.0 # In the bar
const MARK_COLOR = Color(0.165, 0.102, 0.188) # Between health points
const MANA_BAR = Rect2(28, 36, 96, 5) # Its fill, for USUAL_MANA. Longer the more there can be
const USUAL_MANA = 100.0
const MANA_COLOR = Color(0.235, 0.361, 0.816)
const MANA_LIGHT = Color(0.549, 0.863, 0.988)
const MANA_LACKED_COLOR = Color(0.95, 0.5, 0.5)
const LACKED_SECONDS = 0.4 # Placeholder
const BOSS_BAR = Rect2(120, 336, 240, 8) # Its fill
const BOSS_COLOR = Color(0.76, 0.22, 0.38)
const BOSS_LIGHT = Color(0.95, 0.5, 0.5)
const BOSS_BACK = Color(0.1, 0.07, 0.17, 0.85)
const FILL_SPEED = 3.0 # Health points per second, placeholder
const MESSAGE_SECONDS = 4.0 # Placeholder

# Shown until the first update, so the scene also runs by itself
@export var health := 2
@export var maximum_health := 3
@export var spell_icons: Array[SpellIcon] = []
@export var scales_label: Label
@export var message_box: Control
@export var message_label: Label

var _small_keys := 0
var _has_big_key := false
var _boss_title := "" # Empty without a fight
var _boss_part := 0.0 # Of its health
var _message_left := 0.0
var _mana_part := 1.0
var _mana_length := MANA_BAR.size.x
var _lacked_left := 0.0 # Seconds the mana bar still shows that it isn't enough
var _shown_health := 0.0 # Follows the real health


func _ready() -> void:
	texture_repeat = TEXTURE_REPEAT_ENABLED
	for i in spell_icons.size(): spell_icons[i].chosen.connect(spell_clicked.emit.bind(i))
	_shown_health = health


func _process(delta: float) -> void:
	_message_left -= delta
	message_box.visible = _message_left > 0.0
	if _lacked_left > 0.0:
		_lacked_left -= delta
		queue_redraw()
	if _shown_health == health: return
	_shown_health = move_toward(_shown_health, health, FILL_SPEED * delta)
	queue_redraw()


func _draw() -> void:
	if _boss_title: _draw_boss()
	_draw_mana()
	_draw_keys()
	# With a mark between every two health points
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


func _draw_mana():
	var bar := Rect2(MANA_BAR.position, Vector2(_mana_length, MANA_BAR.size.y))
	var fill := Rect2(bar.position, Vector2(roundf(bar.size.x * _mana_part), bar.size.y))
	draw_rect(bar.grow(2), MANA_LACKED_COLOR if _lacked_left > 0.0 else MARK_COLOR)
	draw_rect(bar.grow(1), MenuList.GOLD)
	draw_rect(bar, BOSS_BACK)
	draw_rect(fill, MANA_COLOR)
	draw_rect(Rect2(fill.position, Vector2(fill.size.x, 2)), MANA_LIGHT)


# Only what she has of the dungeon she is in
func _draw_keys():
	var place := KEYS_PLACE
	if _small_keys > 0:
		draw_texture(KEYS[Reward.SMALL_KEY], place)
		draw_string(scales_label.get_theme_font(&"font"), place + Vector2(18, 13), str(_small_keys), HORIZONTAL_ALIGNMENT_LEFT, -1, MenuList.FONT_SIZE)
		place.x += 36.0
	if _has_big_key: draw_texture(KEYS[Reward.BIG_KEY], place)


func show_keys(small: int, has_big: bool):
	_small_keys = small
	_has_big_key = has_big
	queue_redraw()


func _draw_boss():
	var fill := Rect2(BOSS_BAR.position, Vector2(roundf(BOSS_BAR.size.x * _boss_part), BOSS_BAR.size.y))
	draw_rect(BOSS_BAR.grow(3), MenuList.GOLD)
	draw_rect(BOSS_BAR.grow(2), MARK_COLOR)
	draw_rect(BOSS_BAR, BOSS_BACK)
	draw_rect(fill, BOSS_COLOR)
	draw_rect(Rect2(fill.position, Vector2(fill.size.x, 2)), BOSS_LIGHT)
	var place := Vector2(BOSS_BAR.position.x, BOSS_BAR.position.y - 8.0)
	draw_string(TITLE_FONT, place, _boss_title, HORIZONTAL_ALIGNMENT_CENTER, BOSS_BAR.size.x, MenuList.FONT_SIZE, MenuList.PLAIN)


func show_health(current: int, maximum: int):
	health = current
	if maximum != maximum_health: _shown_health = current
	maximum_health = maximum
	queue_redraw()


func show_mana(current: int, maximum: int):
	_mana_part = float(current) / maximum
	_mana_length = roundf(MANA_BAR.size.x * maximum / USUAL_MANA)
	queue_redraw()


# When a spell costs more than there is
func show_lack_of_mana():
	_lacked_left = LACKED_SECONDS


# At the bottom, until its health is gone
func show_boss(title: String, current: int, maximum: int):
	_boss_title = title if current > 0 else ""
	_boss_part = float(current) / maximum
	queue_redraw()


func hide_boss():
	_boss_title = ""
	queue_redraw()


func show_scales(count: int):
	scales_label.text = str(count)


func show_spells(spells: Array[Spell]):
	for i in spell_icons.size(): spell_icons[i].spell = spells[i]


func show_message(text: String):
	message_label.text = text
	_message_left = MESSAGE_SECONDS
