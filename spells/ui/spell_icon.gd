class_name SpellIcon extends Control

# Shows a spell's picture. Used by the HUD, the spell menu and the picker

signal chosen # With a left click

const SLOT = preload("res://assets/art/ui/slot.png")
const FOCUSED_SLOT = preload("res://assets/art/ui/slot_focused.png")

@export var spell: Spell: set = _set_spell

var is_marked := false: set = _set_marked # Looks focused, without the focus


func _ready() -> void:
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)
	mouse_entered.connect(_on_mouse_entered)


func _gui_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	if click and click.pressed and click.button_index == MOUSE_BUTTON_LEFT: chosen.emit()


func _draw() -> void:
	draw_texture(FOCUSED_SLOT if has_focus() or is_marked else SLOT, Vector2.ZERO)
	if spell: draw_texture(spell.icon, ((size - spell.icon.get_size()) / 2).floor())


func _set_spell(value: Spell):
	spell = value
	queue_redraw()


func _set_marked(value: bool):
	is_marked = value
	queue_redraw()


func _on_mouse_entered():
	if focus_mode != FOCUS_NONE: grab_focus()
