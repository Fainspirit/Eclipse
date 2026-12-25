class_name Relay extends Trigger

# On while all its triggers are, also ones in other rooms, such as a fire that a bellows elsewhere feeds

const LIGHT = 96.0 # Pixels, placeholder

@export var triggers: Array[Trigger] = []


func _decide(_delta: float):
	is_on = not triggers.is_empty() and triggers.all(func(trigger: Trigger) -> bool: return trigger.is_on)
	glow = LIGHT if is_on else 0.0


func _sound() -> StringName:
	return &"fire" if is_on else &""
