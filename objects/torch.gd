class_name Torch extends Trigger

# Lit by fire, put out by water

const LIGHT = 96.0 # Pixels, placeholder


func to_data() -> Dictionary:
	return {"is_on": is_on}


func load_data(data: Dictionary):
	_light(data.get("is_on", is_on))


func _on_touched(element: Element.Kind):
	if element == Element.Kind.FIRE: _light(true)
	if element == Element.Kind.WATER: _light(false)


func _light(value: bool):
	is_on = value
	glow = LIGHT if is_on else 0.0
