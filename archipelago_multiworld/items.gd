class_name MultiworldItems extends RefCounted

# What each item of the multiworld gives, from data/items.json, which the apworld shares

const FILE = "res://archipelago_multiworld/data/items.json"
const SPELL_FOLDER = "res://spells/data"

var _items: Dictionary[int, Dictionary] = {} # By id


func _init() -> void:
	for item in JSON.parse_string(FileAccess.get_file_as_string(FILE)): _items[int(item.id)] = item


func name_of(id: int) -> String:
	return _items[id].name if _items.has(id) else "unknown item %d" % id


func give(id: int, player: Player):
	var gives: Dictionary = _items[id].gives if _items.has(id) else {}
	if gives.has("spell"): player.spellbook.learn(load(SPELL_FOLDER.path_join(gives.spell + ".tres")))
	if gives.has("scales"): player.add_scales(int(gives.scales))
	if gives.has("more_health"): player.health.raise_maximum(int(gives.more_health))
