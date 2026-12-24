@abstract class_name Trigger extends Body

# Base for things that are on or off, such as switches. They have an animation for each

signal changed(is_on: bool)

var is_on := false: set = _set_on


func _set_on(value: bool):
	if is_on == value: return
	is_on = value
	Sound.play(&"switch")
	changed.emit(is_on)
	visual.first_animation = "on" if is_on else "off"
