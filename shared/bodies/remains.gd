class_name Remains extends Node2D

# The last animation of a body that is gone. Goes away when it is over

var _sprite: Sprite2D
var _frames_per_second: float
var _age := 0.0


func _init(sprite: Sprite2D, frames_per_second: float) -> void:
	_sprite = sprite
	_frames_per_second = frames_per_second
	add_child(sprite)


func _physics_process(delta: float) -> void:
	_age += delta
	var frame := int(_age * _frames_per_second)
	if frame >= _sprite.hframes: queue_free()
	else: _sprite.frame_coords.x = frame


func show_at(offset: Vector2):
	_sprite.position += offset
