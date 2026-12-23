class_name RunItems extends RefCounted

# What each item of a run gives, from data/items.json

const FILE = "res://world/generator/data/items.json"
const SPELL_FOLDER = "res://spells/data"

var _items: Dictionary[int, Dictionary] = {} # By id


func _init() -> void:
	for item in JSON.parse_string(FileAccess.get_file_as_string(FILE)): _items[int(item.id)] = item


func name_of(id: int) -> String:
	return _items[id].name if _items.has(id) else "unknown item %d" % id


func id_of(item_name: String) -> int:
	for id in _items: if _items[id].name == item_name: return id
	return 0


func give(id: int, player: Player):
	var gives: Dictionary = _items[id].gives if _items.has(id) else {}
	if gives.has("spell"): player.spellbook.learn(load(SPELL_FOLDER.path_join(gives.spell + ".tres")))
	if gives.has("scales"): player.add_scales(int(gives.scales))
	if gives.has("more_health"): player.health.raise_maximum(int(gives.more_health))
