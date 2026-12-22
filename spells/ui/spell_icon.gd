class_name SpellIcon extends Control

# Shows a spell as its color and first letters, until there are real icons. Used by the HUD
# and the spell menu

signal chosen(slot: int)

const FONT_SIZE = 8

@export var spell: Spell: set = _set_spell


func _ready() -> void:
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	mouse_entered.connect(_on_mouse_entered)


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if not click or not click.pressed: return
	if click.button_index == MOUSE_BUTTON_LEFT: chosen.emit(0)
	if click.button_index == MOUSE_BUTTON_RIGHT: chosen.emit(1)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UiColors.FOCUS if has_focus() else UiColors.HUD_BACKGROUND)
	draw_rect(Rect2(Vector2.ONE, size - Vector2(2, 2)), spell.tint if spell else UiColors.EMPTY_SLOT)
	if not spell: return
	var baseline := Vector2(0, size.y / 2 + 3)
	draw_string(ThemeDB.fallback_font, baseline, spell.title.left(2), HORIZONTAL_ALIGNMENT_CENTER, size.x, FONT_SIZE, UiColors.ICON_TEXT)


func _set_spell(value: Spell):
	spell = value
	queue_redraw()


func _on_mouse_entered():
	if focus_mode != FOCUS_NONE: grab_focus()
