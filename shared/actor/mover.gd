class_name Mover
extends Node
## Moves a body: walking in `direction`, or sliding from a push, which overrides walking.

@export var body: CharacterBody2D
@export var speed := 80.0 ## Pixels per second
@export var push_friction := 800.0 ## Pixels per second, per second

var direction := Vector2.ZERO: set = _set_direction
var facing := Vector2.DOWN ## Always one of the four directions

var _push := Vector2.ZERO

func push(velocity: Vector2) -> void:
	_push = velocity

func is_pushed() -> bool:
	return _push != Vector2.ZERO

## Longer than 1 is shortened, so diagonals aren't faster. Facing only changes when the
## body no longer moves that way, so adding a second direction doesn't turn it.
func _set_direction(value: Vector2) -> void:
	direction = value.limit_length()
	if direction == Vector2.ZERO or direction.dot(facing) > 0.01: return
	if absf(direction.x) > absf(direction.y): facing = Vector2(signf(direction.x), 0)
	else: facing = Vector2(0, signf(direction.y))

func _physics_process(delta: float) -> void:
	body.velocity = _push if is_pushed() else direction * speed
	_push = _push.move_toward(Vector2.ZERO, push_friction * delta)
	body.move_and_slide()
