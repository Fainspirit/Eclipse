class_name Pillar extends Body

# Rises out of the ground, and stays until it is told to sink back. Carries what is on it

const FULL_HEIGHT = 64.0 # Pixels, two levels
const SPEED = 80.0 # Pixels per second, placeholder. Slow enough for things to stay on it

var _is_sinking := false


func sink():
	_is_sinking = true


# From 0 to 1
func progress() -> float:
	return tallness / FULL_HEIGHT


func _decide(delta: float):
	tallness = move_toward(tallness, 0.0 if _is_sinking else FULL_HEIGHT, SPEED * delta)
	if _is_sinking: has_vines = false
	if tallness == 0.0: queue_free()
