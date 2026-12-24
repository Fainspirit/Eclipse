class_name Machine extends Trigger

# Runs for `seconds` after a spark, or with `latches` turns on or off with every spark and stays so

const SECONDS = 5.0 # Placeholder

@export var latches := false
@export var seconds := SECONDS # Short ones only overlap when one spark reaches them all

var _power_left := 0.0


func to_data() -> Dictionary:
	return {"is_on": true} if latches and is_on else {}


func load_data(data: Dictionary):
	is_on = data.get("is_on", is_on)


func _decide(delta: float):
	if latches: return
	_power_left -= delta
	is_on = _power_left > 0.0


func _on_touched(element: Element.Kind):
	if element != Element.Kind.SPARK: return
	if latches: is_on = not is_on
	else: _power_left = seconds
