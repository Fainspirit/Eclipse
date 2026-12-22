class_name Machine extends Trigger

# Runs for a while after a spark

const SECONDS = 5.0 # Placeholder

var _power_left := 0.0


func _decide(delta: float):
	_power_left -= delta
	is_on = _power_left > 0.0


func _on_touched(element: Element.Kind):
	if element == Element.Kind.SPARK: _power_left = SECONDS
