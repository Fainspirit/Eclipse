class_name Torch extends Trigger

# Lit by fire, put out by water or cold

const LIGHT = 96.0 # Pixels, placeholder

@export var burn_seconds := 0.0 # Goes out by itself after that. Never at 0
@export var flickers := false # A lit one gutters now and then. Only for show

var _burn_left := 0.0
var _age := 0.0 # Seconds, for flickering


func to_data() -> Dictionary:
	return {"is_on": is_on and burn_seconds <= 0.0}


func load_data(data: Dictionary):
	_light(data.get("is_on", is_on))


func reset():
	_light(false)


func _decide(delta: float):
	if flickers and is_on: _flicker(delta)
	if burn_seconds <= 0.0 or not is_on: return
	_burn_left -= delta
	if _burn_left <= 0.0: _light(false)


func _on_touched(element: Element.Kind):
	if element == Element.Kind.FIRE: _light(true)
	if element in [Element.Kind.WATER, Element.Kind.COLD]: _light(false)


func _flicker(delta: float):
	_age += delta
	var is_low := sin(_age * 13.0) + sin(_age * 31.0) < -1.2
	glow = 0.0 if is_low else LIGHT
	if visual: visual.first_animation = "off" if is_low else "on"


func _light(value: bool):
	is_on = value
	_burn_left = burn_seconds
	glow = LIGHT if is_on else 0.0
