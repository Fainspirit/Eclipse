class_name SpellMenu extends Control

# Pauses the game to choose which spells are ready. It only reports choices

signal spell_chosen(slot: int, spell: Spell)

const CLICKED_SLOT = 1 # The right mouse button already is the first spell's
const ICON = preload("res://spells/ui/spell_icon.tscn")

@export var grid: GridContainer
@export var title_label: Label
@export var description_label: Label


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed(&"menu"): _toggle()
	if not visible: return
	var icon := get_viewport().gui_get_focus_owner() as SpellIcon
	for slot in Spellbook.SLOTS:
		if icon and Input.is_action_just_pressed(&"spell_%d" % (slot + 1)): spell_chosen.emit(slot, icon.spell)


func show_spells(spells: Array[Spell]):
	for child in grid.get_children(): child.queue_free()
	for spell in spells:
		var icon: SpellIcon = ICON.instantiate()
		icon.spell = spell
		icon.focus_mode = FOCUS_ALL
		icon.focus_entered.connect(_describe.bind(spell))
		icon.chosen.connect(func(): spell_chosen.emit(CLICKED_SLOT, spell))
		grid.add_child(icon)


func _toggle():
	if get_tree().paused and not visible: return # The picker or the console is open
	visible = not visible
	get_tree().paused = visible
	if visible and grid.get_child_count() > 0: (grid.get_child(0) as Control).grab_focus()


func _describe(spell: Spell):
	title_label.text = "%s (%d mana)" % [spell.title, spell.cost]
	description_label.text = spell.description
