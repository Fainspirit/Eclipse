class_name Mana extends Node

# What casting spells costs. Comes back slowly by itself, or at once from things that give some

signal changed(current: int, maximum: int)
signal lacked # Something cost more than there is

const PER_SECOND = 4.0 # Placeholder

@export var maximum := 100 # Placeholder

var current := 0: get = _whole

@onready var _exact := float(maximum)


func _physics_process(delta: float) -> void:
	if _exact < maximum: _set_to(_exact + PER_SECOND * delta)


func is_full() -> bool:
	return current >= maximum


# Returns whether there was enough. Takes nothing if not
func spend(cost: int) -> bool:
	if cost > current:
		lacked.emit()
		return false
	if cost > 0: _set_to(_exact - cost)
	return true


func restore(amount: int):
	_set_to(_exact + amount)


func to_data() -> Dictionary:
	return {"current": current}


func load_data(data: Dictionary):
	_set_to(data.get("current", maximum))


func _set_to(value: float):
	var before := current
	_exact = clampf(value, 0.0, maximum)
	if current != before: changed.emit(current, maximum)


func _whole() -> int:
	return int(_exact + 0.001)
