class_name MeleeWeapon extends Node2D

# Appears for a moment when swung. Drawn pointing right

@export var hitbox: Hitbox
@export var picture: Node2D
@export var arc := 1.9 # Radians it sweeps through, placeholder
@export var duration := 0.25 # Seconds, placeholder

var _time_left := 0.0


func _ready() -> void:
	_stop()


func _physics_process(delta: float) -> void:
	if not is_swinging(): return
	_time_left -= delta
	if not is_swinging(): _stop()
	else: _turn_picture()


func is_swinging() -> bool:
	return _time_left > 0.0


# From 0 to 1
func progress() -> float:
	return 1.0 - _time_left / duration


func swing(direction: Vector2):
	rotation = direction.angle()
	_time_left = duration
	Sound.play(&"sword")
	picture.show_behind_parent = direction == Vector2.UP # The hand and hair cover the grip
	_turn_picture()
	hitbox.is_active = true
	picture.show()


# Fast at first, then slower. Mirrored to the left, like the arm that holds it
func _turn_picture():
	var way := -1.0 if Vector2.from_angle(rotation).x < -0.5 else 1.0
	picture.rotation = rotation + way * arc * (0.5 - pow(1.0 - progress(), 2.0))


func _stop():
	_time_left = 0.0
	hitbox.is_active = false
	picture.hide()
