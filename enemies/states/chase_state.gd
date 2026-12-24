class_name ChaseState extends State

# Walks at the target until it gets away, or keeps its distance. Attacks now and then when it is close
# enough and has attacks

@export var wander_state: State
@export var lose_distance := 192.0 # Pixels, placeholder. Must be more than the notice distance
@export var keep_distance := 0.0 # Pixels it stays away
@export var is_still := false # Only attacks move it
@export var attack_states: Array[State] = []
@export var attack_distance := 120.0 # Pixels, placeholder
@export var attack_pause := 1.4 # Seconds between attacks, placeholder

var _pause_left := 0.0
var _last: State # Never the same attack twice, with more than one


func enter(actor: Actor):
	_pause_left = attack_pause * (actor as Enemy).haste()


func tick(actor: Actor, delta: float):
	var target := (actor as Enemy).find_target()
	var distance := actor.global_position.distance_to(target.global_position) if target else INF
	if distance > lose_distance:
		finished.emit(wander_state)
		return
	_pause_left -= delta
	if attack_states and _pause_left <= 0.0 and distance < attack_distance:
		var others := attack_states.filter(func(state: State) -> bool: return state != _last or attack_states.size() == 1)
		_last = others.pick_random()
		finished.emit(_last)
		return
	var way := actor.global_position.direction_to(target.global_position)
	if is_still: actor.direction = Vector2.ZERO
	elif distance < keep_distance * 0.8: actor.direction = -way
	elif distance < keep_distance: actor.direction = Vector2.ZERO
	else: actor.direction = way
	if keep_distance or is_still: (actor as Enemy).face(target.global_position)
