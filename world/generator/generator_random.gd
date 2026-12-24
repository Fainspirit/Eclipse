class_name GeneratorRandom extends RefCounted

# RANDOM generation: makes or shuffles worlds, for the randomizer and multiworlds.
#
# Random numbers that are the same here and in the apworld's plan.py, so both make the same world
# from a seed. Godot's own generator doesn't exist in Python

var _state: int


func _init(seed_number: int) -> void:
	_state = posmod(seed_number, 2147483646) + 1
	for i in 4: below(1)


func below(limit: int) -> int:
	_state = _state * 48271 % 2147483647
	return _state % limit


# Both ends included
func between(lowest: int, highest: int) -> int:
	return lowest + below(highest - lowest + 1)


func pick(values: Array) -> Variant:
	return values[below(values.size())]


# In random order
func sample(values: Array, count: int) -> Array:
	var rest := values.duplicate()
	var chosen := []
	for i in mini(count, rest.size()): chosen.append(rest.pop_at(below(rest.size())))
	return chosen
