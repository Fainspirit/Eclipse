class_name Reward extends Resource

# What the player gets from something, such as a chest, a pickup, a quest or an item of a run. New kinds of things to
# get only need a property and a line in each function here

const DRAGON_HEART = preload("res://assets/art/dragon_heart/idle.png")
const MANA_HEART = preload("res://assets/art/mana_heart/idle.png")
const SMALL_KEY = &"small"
const BIG_KEY = &"big"
const KEY_PICTURES = {SMALL_KEY: preload("res://assets/art/small_key/idle.png"), BIG_KEY: preload("res://assets/art/big_key/idle.png")}
const HEART = preload("res://assets/art/heart/idle.png")
const GOLDEN_SCALE = preload("res://assets/art/golden_scale/idle.png")

@export var spell: Spell
@export var scales := 0 # Golden ones
@export var more_health := 0 # Added to the most she can have
@export var more_mana := 0 # The same for mana. No way may ever count on it
@export var healing := 0
@export var mana := 0
@export var key := &"" # SMALL_KEY or BIG_KEY, for doors of the area it is found in


# Healing and mana are wasted on who has all of it
func is_useful_to(player: Player) -> bool:
	if spell or key or scales > 0 or more_health > 0 or more_mana > 0: return true
	return healing > 0 and player.health.current < player.health.maximum or mana > 0 and not player.mana.is_full()


func give_to(player: Player):
	if spell: player.spellbook.learn(spell)
	if key: player.add_key((player.space as Room).area_name(), key)
	if more_health > 0: player.health.raise_maximum(more_health)
	if more_mana > 0: player.mana.raise_maximum(more_mana)
	if healing > 0: player.health.heal(healing)
	if mana > 0: player.mana.restore(mana)
	if scales > 0: player.add_scales(scales)


# New and lasting, so worth a fanfare
func is_grand() -> bool:
	return spell != null or key == BIG_KEY or more_health > 0 or more_mana > 0


# A strip of square frames. Null when it has nothing to show
func picture() -> Texture2D:
	if spell: return spell.icon
	if key: return KEY_PICTURES[key]
	if more_health > 0: return DRAGON_HEART
	if more_mana > 0: return MANA_HEART
	if healing > 0: return HEART
	return GOLDEN_SCALE if scales > 0 else null


# For a message
func describe() -> String:
	var parts: PackedStringArray
	if spell: parts.append(spell.title)
	if key: parts.append("a %s key" % key)
	if scales == 1: parts.append("a golden scale")
	if scales > 1: parts.append("%d golden scales" % scales)
	if more_health > 0: parts.append("more health")
	if more_mana > 0: parts.append("more mana")
	if healing > 0: parts.append("healing")
	if mana > 0: parts.append("mana")
	return ", ".join(parts)
