class_name SpellIcon extends Control

# Shows a spell's picture. Used by the HUD and the spell menu

signal chosen(slot: int)

const SLOT = preload("res://assets/art/ui/slot.png")
const FOCUSED_SLOT = preload("res://assets/art/ui/slot_focused.png")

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
	draw_texture(FOCUSED_SLOT if has_focus() else SLOT, Vector2.ZERO)
	if spell: draw_texture(spell.icon, ((size - spell.icon.get_size()) / 2).floor())


func _set_spell(value: Spell):
	spell = value
	queue_redraw()


func _on_mouse_entered():
	if focus_mode != FOCUS_NONE: grab_focus()
