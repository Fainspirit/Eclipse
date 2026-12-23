class_name ChaseState extends State

# Walks straight at the target until it gets away

@export var wander_state: State
@export var lose_distance := 192.0 # Pixels, placeholder. Must be more than the notice distance


func tick(actor: Actor, _delta: float):
	var target := (actor as Enemy).find_target()
	if not target or actor.global_position.distance_to(target.global_position) > lose_distance:
		finished.emit(wander_state)
		return
	actor.direction = actor.global_position.direction_to(target.global_position)
