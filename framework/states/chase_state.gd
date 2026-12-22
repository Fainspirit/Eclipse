class_name ChaseState
extends State
## Walks straight at the target until it gets away.

@export var mover: Mover
@export var target_group := &"player"
@export var lose_distance := 96.0 ## More than the distance it is noticed at
@export var next_state := &"Wander"

func tick(_delta: float) -> void:
	var target: Node2D = get_tree().get_first_node_in_group(target_group)
	if target == null or mover.body.global_position.distance_to(target.global_position) > lose_distance:
		machine.go(next_state)
		return
	mover.direction = mover.body.global_position.direction_to(target.global_position)
