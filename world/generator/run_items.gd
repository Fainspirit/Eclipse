class_name RunItems extends RefCounted

# BOTH: used for random worlds and for drawn ones.
#
# What each item of a run gives, from data/items.json

const FILE = "res://world/generator/data/items.json"
const PICTURES = "res://assets/art/items" # Of items that aren't shown by what they give
const SPELL_FOLDER = "res://spells/data"

var _items: Dictionary[int, Dictionary] = {} # By id


func _init() -> void:
	for item in JSON.parse_string(FileAccess.get_file_as_string(FILE)): _items[int(item.id)] = item


func all() -> Array[Dictionary]:
	return _items.values()


func name_of(id: int) -> String:
	return _items[id].name if _items.has(id) else "unknown item %d" % id


func id_of(item_name: String) -> int:
	for id in _items: if _items[id].name == item_name: return id
	return 0


# New and lasting, so worth a fanfare
func is_grand(id: int) -> bool:
	return _items.has(id) and (_items[id].gives.is_empty() or _reward_of(_items[id].gives).is_grand())


# A strip of square frames. Things from other games are wrapped
func picture_of(id: int) -> Texture2D:
	var item: Dictionary = _items.get(id, {"picture": "parcel", "gives": {}})
	if item.has("picture"): return load(PICTURES.path_join(item.picture + ".png"))
	return _reward_of(item.gives).picture()


func give(id: int, player: Player):
	if _items.has(id): _reward_of(_items[id].gives).give_to(player)


# `gives` names properties of a Reward
func _reward_of(gives: Dictionary) -> Reward:
	var reward := Reward.new()
	for part: String in gives: reward.set(part, load(SPELL_FOLDER.path_join(gives.spell + ".tres")) if part == "spell" else gives[part])
	return reward
