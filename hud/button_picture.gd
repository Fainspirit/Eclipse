extends TextureRect

# Shows which button to press, on the keyboard and mouse or on a controller: whichever was
# used last

const STICK_THRESHOLD = 0.5 # Less is a stick that doesn't rest in the middle

@export var controller_texture: Texture2D

@onready var _keyboard_texture := texture


func _input(event: InputEvent) -> void:
	var motion := event as InputEventJoypadMotion
	if event is InputEventJoypadButton or motion and absf(motion.axis_value) > STICK_THRESHOLD: texture = controller_texture
	elif event is InputEventKey or event is InputEventMouseButton: texture = _keyboard_texture
