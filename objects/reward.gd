class_name Reward extends Resource

# What the player gets from something, such as a chest

const DRAGON_HEART = preload("res://assets/art/dragon_heart/idle.png")
const HEART = preload("res://assets/art/heart/idle.png")
const GOLDEN_SCALE = preload("res://assets/art/golden_scale/idle.png")

@export var spell: Spell
@export var scales := 0 # Golden ones
@export var more_health := 0 # Added to the most she can have
@export var healing := 0
@export var mana := 0


# A strip of square frames. Null when it has nothing to show
func picture() -> Texture2D:
	if spell: return spell.icon
	if more_health > 0: return DRAGON_HEART
	if healing > 0: return HEART
	return GOLDEN_SCALE if scales > 0 else null


# For a message
func describe() -> String:
	var parts: PackedStringArray
	if spell: parts.append(spell.title)
	if scales == 1: parts.append("a golden scale")
	if scales > 1: parts.append("%d golden scales" % scales)
	if more_health > 0: parts.append("more health")
	if healing > 0: parts.append("healing")
	if mana > 0: parts.append("mana")
	return ", ".join(parts)
