class_name Torch extends Trigger

# Lit by fire, put out by water

const LIGHT = 96.0 # Pixels, placeholder

@export var burn_seconds := 0.0 # Goes out by itself after that. Never at 0

var _burn_left := 0.0


func to_data() -> Dictionary:
	return {"is_on": is_on and burn_seconds <= 0.0}


func load_data(data: Dictionary):
	_light(data.get("is_on", is_on))


func reset():
	_light(false)


func _decide(delta: float):
	if burn_seconds <= 0.0 or not is_on: return
	_burn_left -= delta
	if _burn_left <= 0.0: _light(false)


func _on_touched(element: Element.Kind):
	if element == Element.Kind.FIRE: _light(true)
	if element == Element.Kind.WATER: _light(false)


func _light(value: bool):
	is_on = value
	_burn_left = burn_seconds
	glow = LIGHT if is_on else 0.0
