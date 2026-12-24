class_name StatueState extends State

# Sits as a statue until the target is near, then waits a moment before its attack

@export var attack_state: State
@export var near_distance := 128.0 # Pixels, placeholder
@export var pause_seconds := 0.6 # Awake, before it attacks, placeholder
@export var statue_pose := &"statue"

var _left := 0.0


func enter(actor: Actor):
	_left = pause_seconds
	actor.direction = Vector2.ZERO
	_look(actor as Enemy)


func tick(actor: Actor, delta: float):
	var target := _look(actor as Enemy)
	if not target:
		_left = pause_seconds
		return
	(actor as Enemy).face(target.global_position)
	_left -= delta
	if _left <= 0.0: finished.emit(attack_state)


# Turns to stone or wakes. Returns the target that is near, or null
func _look(enemy: Enemy) -> Body:
	var target := enemy.find_target()
	if target and enemy.global_position.distance_to(target.global_position) > near_distance: target = null
	var pose := &"" if target else statue_pose
	if enemy.pose != pose:
		enemy.pose = pose
		enemy.update_harm()
	return target
