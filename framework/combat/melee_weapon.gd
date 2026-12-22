class_name MeleeWeapon
extends Node2D
## Appears for a moment when swung. Draw it pointing right.

@export var hitbox: Hitbox
@export var duration := 0.25 ## Seconds

var _time_left := 0.0

func _ready() -> void:
	_stop()

func is_swinging() -> bool:
	return _time_left > 0.0

func swing(direction: Vector2) -> void:
	rotation = direction.angle()
	_time_left = duration
	hitbox.active = true
	show()

func _physics_process(delta: float) -> void:
	if not is_swinging(): return
	_time_left -= delta
	if _time_left <= 0.0: _stop()

func _stop() -> void:
	_time_left = 0.0
	hitbox.active = false
	hide()
