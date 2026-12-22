class_name MeleeWeapon extends Node2D

# Appears for a moment when swung. Drawn pointing right

@export var hitbox: Hitbox
@export var picture: Node2D
@export var duration := 0.25 # Seconds, placeholder

var _time_left := 0.0


func _ready() -> void:
	_stop()


func _physics_process(delta: float) -> void:
	if not is_swinging(): return
	_time_left -= delta
	if not is_swinging(): _stop()


func is_swinging() -> bool:
	return _time_left > 0.0


func swing(direction: Vector2):
	rotation = direction.angle()
	picture.rotation = rotation
	_time_left = duration
	hitbox.is_active = true
	picture.show()


func _stop():
	_time_left = 0.0
	hitbox.is_active = false
	picture.hide()
