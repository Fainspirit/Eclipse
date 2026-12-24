@abstract class_name Trigger extends Body

# Base for things that are on or off, such as switches. They have an animation for each. Some, such as an
# ambush, can't be seen

signal changed(is_on: bool)

var is_on := false: set = _set_on


# Hook: off again, for a sequence that went wrong
func reset():
	is_on = false


# Hook: silent ones only watch
func _sound() -> StringName:
	return &"switch" if visual else &""


func _set_on(value: bool):
	if is_on == value: return
	is_on = value
	if _sound(): Sound.play(_sound())
	changed.emit(is_on)
	if visual: visual.first_animation = "on" if is_on else "off"
