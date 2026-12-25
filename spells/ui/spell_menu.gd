class_name SpellMenu extends Control

# Pauses the game to choose which spells are ready, with a second page for what she carries. It only reports choices. The keys for walking move through the
# spells, too. The pick up button readies one as the first

signal spell_chosen(slot: int, spell: Spell)

const CLICKED_SLOT = 1 # The right mouse button already is the first spell's
const SIDES: Dictionary[StringName, Side] = {&"move_up": SIDE_TOP, &"move_down": SIDE_BOTTOM, &"move_left": SIDE_LEFT, &"move_right": SIDE_RIGHT}
const PICK = &"grab"
const TURN_PAGE: Array[StringName] = [&"next_spell_1", &"next_spell_2"]
const TABS = ["Spells", "Things"]
const TAB_PLACE = Rect2(150, 338, 180, 18)
const ICON = preload("res://spells/ui/spell_icon.tscn")

@export var grid: GridContainer
@export var title_label: Label
@export var description_label: Label
@export var things: ThingsPage
@export var spell_parts: Array[Control] = [] # Only shown with the spells

var page := 0

var _tabs := Control.new() # Drawn over the background


func _ready() -> void:
	_tabs.mouse_filter = MOUSE_FILTER_IGNORE
	_tabs.draw.connect(_draw_tabs)
	add_child(_tabs)


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed(&"menu"): _toggle()
	if not visible: return
	var icon := get_viewport().gui_get_focus_owner() as SpellIcon
	if page != 0: return
	for slot in Spellbook.SLOTS:
		if icon and Input.is_action_just_pressed(&"spell_%d" % (slot + 1)): spell_chosen.emit(slot, icon.spell)


# Before the focus moves by itself, or arrow keys would count twice. It does so with a stick
func _input(event: InputEvent) -> void:
	if not visible: return
	if event is InputEventMouseButton: _click_tab(event)
	if event is InputEventMouse or event is InputEventJoypadMotion: return
	if TURN_PAGE.any(func(action: StringName) -> bool: return event.is_action_pressed(action)):
		show_page(1 - page)
		get_viewport().set_input_as_handled()
		return
	if page == 1:
		if (MenuList.CANCEL + [&"pause"]).any(func(action: StringName) -> bool: return event.is_action_pressed(action)):
			_close()
			get_viewport().set_input_as_handled()
		return
	var icon := get_viewport().gui_get_focus_owner() as SpellIcon
	if not icon: return
	for action in SIDES:
		if not event.is_action_pressed(action, true): continue
		var next := icon.find_valid_focus_neighbor(SIDES[action])
		if next: next.grab_focus()
		get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(PICK): spell_chosen.emit(0, icon.spell)
	elif MenuList.CANCEL.any(func(action: StringName) -> bool: return event.is_action_pressed(action)): _close()
	else: return
	get_viewport().set_input_as_handled()


func show_spells(spells: Array[Spell]):
	for child in grid.get_children(): child.queue_free()
	for spell in spells:
		var icon: SpellIcon = ICON.instantiate()
		icon.spell = spell
		icon.focus_mode = FOCUS_ALL
		icon.focus_entered.connect(_describe.bind(spell))
		icon.chosen.connect(func(): spell_chosen.emit(CLICKED_SLOT, spell))
		grid.add_child(icon)


func show_page(index: int):
	page = index
	for part in spell_parts: part.visible = page == 0
	things.visible = page == 1
	things.queue_redraw()
	if page == 0 and grid.get_child_count() > 0: (grid.get_child(0) as Control).grab_focus()
	else: get_viewport().gui_release_focus()
	_tabs.queue_redraw()


func _draw_tabs():
	var font := get_theme_default_font()
	var width := TAB_PLACE.size.x / TABS.size()
	for i in TABS.size():
		_tabs.draw_string(font, TAB_PLACE.position + Vector2(width * i, 13), TABS[i], HORIZONTAL_ALIGNMENT_CENTER, width, MenuList.FONT_SIZE, MenuList.GOLD if i == page else MenuList.DIM)


func _click_tab(event: InputEventMouseButton):
	var place := get_global_transform_with_canvas().affine_inverse() * event.position
	if event.pressed and event.button_index == MOUSE_BUTTON_LEFT and TAB_PLACE.has_point(place): show_page(int((place.x - TAB_PLACE.position.x) / (TAB_PLACE.size.x / TABS.size())))


func _toggle():
	if get_tree().paused and not visible: return # The picker or the console is open
	if visible:
		_close()
		return
	show()
	get_tree().paused = true
	show_page(0)


# A moment later, so the button that closed it does nothing else
func _close():
	hide()
	for i in 2: await get_tree().physics_frame
	if not visible: get_tree().paused = false


func _describe(spell: Spell):
	title_label.text = "%s (%d mana)" % [spell.title, spell.cost]
	description_label.text = spell.description
