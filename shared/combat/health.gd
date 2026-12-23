class_name Health extends Node

# Counts health points. It only reports running out; the owner decides what that does

signal changed(current: int, maximum: int)
signal died

@export var maximum := 3 # Placeholder

@onready var current := maximum


func is_empty() -> bool:
	return current <= 0


func damage(amount: int):
	if is_empty() or amount <= 0: return
	current = maxi(0, current - amount)
	changed.emit(current, maximum)
	if is_empty(): died.emit()


# Heals completely too
func raise_maximum(amount: int):
	maximum += amount
	current = maximum
	changed.emit(current, maximum)


func to_data() -> Dictionary:
	return {"current": current, "maximum": maximum}


func load_data(data: Dictionary):
	maximum = data.get("maximum", maximum)
	current = clampi(data.get("current", maximum), 1, maximum)
	changed.emit(current, maximum)


# Doesn't bring back the dead
func heal(amount: int):
	if is_empty(): return
	current = mini(maximum, current + amount)
	changed.emit(current, maximum)
