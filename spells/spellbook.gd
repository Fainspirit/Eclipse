class_name Spellbook extends Node

# The spells someone knows, which ones are ready, and what they have created. Each spell can
# have one creation at a time, which goes away when the spell is swapped out

signal slots_changed(slots: Array[Spell])
signal known_changed(known: Array[Spell])
signal thought_heard(text: String)

const FOLDER = "res://spells/data"
const SLOTS = 2

@export var knows_everything := true # Until there are areas to learn spells in

var known: Array[Spell] = []
var slots: Array[Spell] = []

var _undos: Dictionary[Spell, Callable] = {} # Removes what each spell created
var _marks: Dictionary[Spell, Variant] = {} # For spells cast in two parts


func _ready() -> void:
	slots.resize(SLOTS)
	if not knows_everything: return
	for spell in load_all(): learn(spell)


# Every spell there is, by file name, so adding a file adds a spell
static func load_all() -> Array[Spell]:
	var spells: Array[Spell] = []
	for file in ResourceLoader.list_directory(FOLDER):
		if file.begins_with("test_") or file.get_extension() != "tres": continue
		spells.append(load(FOLDER.path_join(file)))
	return spells


func learn(spell: Spell):
	if spell in known: return
	known.append(spell)
	var free_slot := slots.find(null)
	if free_slot >= 0: equip(free_slot, spell)
	known_changed.emit(known)


func to_data() -> Dictionary:
	var name_of := func(spell: Spell) -> String: return ResourceUID.path_to_uid(spell.resource_path) if spell else ""
	return {"known": known.map(name_of), "slots": slots.map(name_of)}


# Skips spells that don't exist any more
func load_data(data: Dictionary):
	forget_all()
	for spell in data.get("known", []): if ResourceLoader.exists(spell): learn(load(spell))
	var saved_slots: Array = data.get("slots", [])
	for i in mini(SLOTS, saved_slots.size()):
		if ResourceLoader.exists(saved_slots[i]) and load(saved_slots[i]) in known: equip(i, load(saved_slots[i]))


func forget_all():
	clear_all_creations()
	known.clear()
	slots.fill(null)
	slots_changed.emit(slots)
	known_changed.emit(known)


# Trades places when the spell is already in another slot
func equip(slot: int, spell: Spell):
	var replaced := slots[slot]
	if replaced == spell: return
	var other_slot := slots.find(spell)
	slots[slot] = spell
	if other_slot >= 0: slots[other_slot] = replaced
	elif replaced: clear_creation(replaced)
	slots_changed.emit(slots)


# Skips the spell in the other slot
func equip_next(slot: int):
	if known.size() <= SLOTS: return
	var index := known.find(slots[slot])
	for i in range(1, known.size()):
		var spell := known[(index + i) % known.size()]
		if spell in slots: continue
		equip(slot, spell)
		return


func cast(spell: Spell, caster: Actor):
	if caster.space: spell.cast(SpellCast.new(caster, self))


# Replaces the spell's previous creation
func set_creation(spell: Spell, undo: Callable):
	clear_creation(spell)
	_undos[spell] = undo


func has_creation(spell: Spell) -> bool:
	return _undos.has(spell)


func clear_creation(spell: Spell):
	_marks.erase(spell)
	if not _undos.has(spell): return
	var undo := _undos[spell]
	_undos.erase(spell)
	undo.call()


func clear_all_creations():
	for spell: Spell in _undos.keys() + _marks.keys(): clear_creation(spell)


func set_mark(spell: Spell, mark: Variant):
	_marks[spell] = mark


# Null when there is none
func mark_of(spell: Spell) -> Variant:
	return _marks.get(spell)


func remove_mark(spell: Spell):
	_marks.erase(spell)
