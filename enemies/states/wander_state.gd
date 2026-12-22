class_name WanderState extends State

# Walks in random directions with pauses, until the target comes close

const DIRECTIONS: Array[Vector2] = [Vector2.ZERO, Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]

@export var chase_state: State
@export var target_group := &"player"
@export var notice_distance := 64.0 # Pixels, placeholder
@export var shortest_walk := 0.5 # Seconds, placeholder
@export var longest_walk := 1.5 # Seconds, placeholder

var _time_left := 0.0


func enter(_actor: Actor):
	_time_left = 0.0


func tick(actor: Actor, delta: float):
	var target: Node2D = get_tree().get_first_node_in_group(target_group)
	if target and actor.global_position.distance_to(target.global_position) < notice_distance:
		finished.emit(chase_state)
		return
	_time_left -= delta
	if _time_left > 0.0: return
	_time_left = randf_range(shortest_walk, longest_walk)
	actor.direction = DIRECTIONS.pick_random()
