class_name Surface extends RefCounted

# What something stands on, or would land on

var height := 0.0 # Pixels
var body: Body # Null for the ground


func _init(surface_height: float, surface_body: Body = null) -> void:
	height = surface_height
	body = surface_body
