@abstract class_name AttackState extends State

# Base for an attack: winds up in a pose, strikes, and stands still for a moment after it

@export var next_state: State
@export var windup_seconds := 0.6 # A warning to the player. Placeholder
@export var rest_seconds := 0.4 # Placeholder
@export var windup_pose := &"windup" # Animations, where it has them
@export var strike_pose := &"charge"

var _age := 0.0
var _has_struck := false
var _rested := -1.0 # Negative until the strike is over


func enter(actor: Actor):
	_age = 0.0
	_has_struck = false
	_rested = -1.0
	actor.direction = Vector2.ZERO
	(actor as Enemy).pose = windup_pose


func exit(actor: Actor):
	(actor as Enemy).pose = &""
	actor.direction = Vector2.ZERO


func tick(actor: Actor, delta: float):
	var enemy := actor as Enemy
	_age += delta
	if _rested >= 0.0:
		_rested += delta
		if _rested >= rest_seconds: finished.emit(next_state)
	elif _has_struck:
		if not _go_on(enemy, delta): _rest(enemy)
	elif _age < windup_seconds * enemy.haste(): _wind_up(enemy)
	else:
		_has_struck = true
		_age = 0.0
		enemy.pose = strike_pose
		if not _strike(enemy): _rest(enemy)


# Hook: turns to the target by default
func _wind_up(enemy: Enemy):
	var target := enemy.find_target()
	if target: enemy.face(target.global_position)


# Hook: once. Returns whether it goes on
func _strike(_enemy: Enemy) -> bool:
	return false


# Hook: every tick after the strike. Returns whether it goes on
func _go_on(_enemy: Enemy, _delta: float) -> bool:
	return false


func _rest(enemy: Enemy):
	_rested = 0.0
	enemy.direction = Vector2.ZERO
	enemy.pose = &""
