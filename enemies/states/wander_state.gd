class_name WanderState
extends State
## Walks in random directions with pauses, until the target comes close.

@export var mover: Mover
@export var target_group := &"player"
@export var notice_distance := 64.0
@export var next_state := &"Chase"

var _time_left := 0.0

func enter() -> void:
	_time_left = 0.0

func tick(delta: float) -> void:
	var target: Node2D = get_tree().get_first_node_in_group(target_group)
	if target and mover.body.global_position.distance_to(target.global_position) < notice_distance:
		machine.go(next_state)
		return
	_time_left -= delta
	if _time_left > 0.0: return
	_time_left = randf_range(0.5, 1.5)
	mover.direction = [Vector2.ZERO, Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT].pick_random()
