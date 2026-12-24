class_name RunItems extends RefCounted

# What each item of a run gives, from data/items.json

const FILE = "res://world/generator/data/items.json"
const PICTURES = "res://assets/art/items" # Of items that aren't shown by what they give
const SPELL_FOLDER = "res://spells/data"

var _items: Dictionary[int, Dictionary] = {} # By id


func _init() -> void:
	for item in JSON.parse_string(FileAccess.get_file_as_string(FILE)): _items[int(item.id)] = item


func name_of(id: int) -> String:
	return _items[id].name if _items.has(id) else "unknown item %d" % id


func id_of(item_name: String) -> int:
	for id in _items: if _items[id].name == item_name: return id
	return 0


# A strip of square frames. Things from other games are wrapped
func picture_of(id: int) -> Texture2D:
	var item: Dictionary = _items.get(id, {"picture": "parcel", "gives": {}})
	if item.has("picture"): return load(PICTURES.path_join(item.picture + ".png"))
	var reward := Reward.new()
	if item.gives.has("spell"): reward.spell = load(SPELL_FOLDER.path_join(item.gives.spell + ".tres"))
	reward.scales = int(item.gives.get("scales", 0))
	reward.more_health = int(item.gives.get("more_health", 0))
	return reward.picture()


func give(id: int, player: Player):
	var gives: Dictionary = _items[id].gives if _items.has(id) else {}
	if gives.has("spell"): player.spellbook.learn(load(SPELL_FOLDER.path_join(gives.spell + ".tres")))
	if gives.has("scales"): player.add_scales(int(gives.scales))
	if gives.has("more_health"): player.health.raise_maximum(int(gives.more_health))
