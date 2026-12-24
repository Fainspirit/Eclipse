class_name Parity extends Trigger

# On while an odd number of its parts are on, so any one of several levers changes it over. Can't be seen

@export var parts: Array[Trigger] = []


func _decide(_delta: float):
	is_on = parts.filter(func(part: Trigger) -> bool: return part.is_on).size() % 2 == 1
