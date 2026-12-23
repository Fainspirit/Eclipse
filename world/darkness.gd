class_name Darkness extends Node2D

# Covers a space in black, except around bodies that glow

const COLOR = Color(0.02, 0.02, 0.06, 0.94)
const EDGE = 40.0 # Pixels over which a light fades
const MOST_LIGHTS = 32 # As in the shader
const SHADER = preload("res://world/darkness.gdshader")

var _space: Space


func _init(space: Space) -> void:
	_space = space
	z_index = 2
	material = ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter(&"edge", EDGE)


func _process(_delta: float) -> void:
	var lights := PackedVector3Array()
	for body in _space.bodies:
		var radius := body.light_radius()
		if radius <= 0.0 or lights.size() == MOST_LIGHTS: continue
		var center := body.global_position - _space.global_position - Vector2(0, body.elevation)
		lights.append(Vector3(center.x, center.y, radius))
	material.set_shader_parameter(&"light_count", lights.size())
	material.set_shader_parameter(&"lights", lights)


func _draw() -> void:
	draw_rect(Rect2(0, -Space.TILE, _space.size.x, _space.size.y + Space.TILE), COLOR)
