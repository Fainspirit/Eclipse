class_name Torch extends Trigger

# Lit by fire, put out by water

const LIGHT = 48.0 # Pixels, placeholder


func _on_touched(element: Element.Kind):
	if element == Element.Kind.FIRE: is_on = true
	if element == Element.Kind.WATER: is_on = false
	glow = LIGHT if is_on else 0.0
