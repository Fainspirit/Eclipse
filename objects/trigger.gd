@abstract class_name Trigger extends Body

# Base for things that are on or off, such as switches

signal changed(is_on: bool)

var is_on := false: set = _set_on


func _set_on(value: bool):
	if is_on == value: return
	is_on = value
	changed.emit(is_on)
	modulate = Color.WHITE if is_on else Color(0.6, 0.6, 0.6)
