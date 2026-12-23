class_name SpellPicker extends Control

# Quick swap. A tap on its button asks for the next spell. Holding it pauses the game and shows every
# spell in its own place, with a cursor; letting go picks the spell there. It only reports both

signal next_wanted(slot: int)
signal spell_chosen(slot: int, spell: Spell)

const NOBODY = -1
const HOLD_SECONDS = 0.2 # Longer than a tap. Placeholder
const REPEAT_DELAY = 0.35 # Seconds until the cursor goes on by itself, placeholder
const REPEAT_SECONDS = 0.12 # Between its steps then, placeholder
const STICK_THRESHOLD = 0.5
const SIDEWAYS_COST = 3.0 # How much worse a spell is for each step beside the cursor's way
const ICON = preload("res://spells/ui/spell_icon.tscn")

@export var grid: GridContainer
@export var title_label: Label
@export var button_pictures: Array[Control] = [] # Of each slot's spell button

var _icons: Array[SpellIcon] = []
var _known: Array[Spell] = []
var _slots: Array[Spell] = []
var _slot := NOBODY # Whose button is held
var _held := 0.0 # Seconds
var _cursor := 0
var _way := Vector2i.ZERO # Where the cursor was told to go
var _repeat_left := INF


func _ready() -> void:
	hide()
	for spell in Spellbook.load_all():
		var icon: SpellIcon = ICON.instantiate()
		icon.mouse_filter = MOUSE_FILTER_IGNORE
		icon.set_meta(&"spell", spell)
		grid.add_child(icon)
		_icons.append(icon)


func _process(delta: float) -> void:
	if _slot == NOBODY:
		_look_for_button()
		return
	if visible: _move_cursor(delta)
	elif get_tree().paused: # Something else opened meanwhile
		_slot = NOBODY
		return
	_held += delta
	if not Input.is_action_pressed(_action(_slot)): _let_go()
	elif not visible and _held >= HOLD_SECONDS and _known: _open()


func _input(event: InputEvent) -> void:
	var motion := event as InputEventMouseMotion
	if not visible or not motion or not motion.relative: return
	for i in _icons.size():
		if _icons[i].spell and _icons[i].get_global_rect().has_point(motion.position): _point_at(i)


func show_known(spells: Array[Spell]):
	_known = spells
	for icon in _icons:
		var spell: Spell = icon.get_meta(&"spell")
		icon.spell = spell if spell in spells else null


func show_slots(spells: Array[Spell]):
	_slots = spells


func _look_for_button():
	if get_tree().paused: return
	for i in Spellbook.SLOTS:
		if not Input.is_action_just_pressed(_action(i)): continue
		_slot = i
		_held = 0.0
		return


func _open():
	show()
	get_tree().paused = true
	for i in button_pictures.size(): button_pictures[i].visible = i == _slot
	_way = _pressed_way() # Walking on doesn't move the cursor
	_repeat_left = INF
	var ready_index := _icons.find_custom(func(icon: SpellIcon) -> bool: return icon.spell and icon.spell == _slots[_slot])
	_point_at(ready_index if ready_index >= 0 else _icons.find_custom(func(icon: SpellIcon) -> bool: return icon.spell != null))


func _let_go():
	var slot := _slot
	_slot = NOBODY
	if not visible:
		next_wanted.emit(slot)
		return
	hide()
	get_tree().paused = false
	spell_chosen.emit(slot, _icons[_cursor].spell)


func _move_cursor(delta: float):
	var way := _pressed_way()
	_repeat_left -= delta
	if way != _way: _repeat_left = REPEAT_DELAY
	elif way and _repeat_left <= 0.0: _repeat_left = REPEAT_SECONDS
	else: return
	_way = way
	if way: _step(way)


# To the closest known spell that way, or around to the other side
func _step(way: Vector2i):
	var here := _place(_cursor)
	var rows := ceili(float(_icons.size()) / grid.columns)
	var around := grid.columns if way.x else rows
	var best := _cursor
	var least := INF
	for i in _icons.size():
		if not _icons[i].spell or i == _cursor: continue
		var offset := _place(i) - here
		var ahead := posmod(offset.x * way.x + offset.y * way.y, around)
		var beside := absi(offset.y if way.x else offset.x)
		var cost := ahead + beside * SIDEWAYS_COST
		if ahead == 0 or cost >= least: continue
		best = i
		least = cost
	_point_at(best)


func _point_at(index: int):
	_icons[_cursor].is_marked = false
	_cursor = index
	_icons[_cursor].is_marked = true
	title_label.text = _icons[_cursor].spell.title


func _place(index: int) -> Vector2i:
	return Vector2i(index % grid.columns, index / grid.columns)


func _pressed_way() -> Vector2i:
	var pointed := Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	if pointed.length() < STICK_THRESHOLD: return Vector2i.ZERO
	return Vector2i(int(signf(pointed.x)), 0) if absf(pointed.x) >= absf(pointed.y) else Vector2i(0, int(signf(pointed.y)))


func _action(slot: int) -> StringName:
	return &"next_spell_%d" % (slot + 1)
