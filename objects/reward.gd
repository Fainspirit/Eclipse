class_name Reward extends Resource

# What the player gets from something, such as a chest

@export var spell: Spell
@export var scales := 0 # Golden ones
@export var more_health := 0 # Added to the most she can have
@export var healing := 0


# For a message
func describe() -> String:
	var parts: PackedStringArray
	if spell: parts.append(spell.title)
	if scales == 1: parts.append("a golden scale")
	if scales > 1: parts.append("%d golden scales" % scales)
	if more_health > 0: parts.append("more health")
	if healing > 0: parts.append("healing")
	return ", ".join(parts)
