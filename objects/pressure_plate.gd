class_name PressurePlate extends Trigger

# On while something that isn't light stands on it, or only one kind of thing

@export var only := "" # Such as boar, whatever it weighs. Anything that isn't light without one
@export var is_for_things := false # Her own weight doesn't count
@export var feels_light_things := false # Such as crates, once they lie still. What is only blown over it doesn't count


func _decide(_delta: float):
	var is_pressed := false
	for body in space.bodies_in(bounds(), elevation - 1.0, elevation + 1.0, self):
		if body.is_grounded and _feels(body) and not (is_for_things and body is Player): is_pressed = true
	is_on = is_pressed


func _feels(body: Body) -> bool:
	if only: return body.is_kind(only)
	return body.weight() != Weight.LIGHT or feels_light_things and not body.is_pushed()
