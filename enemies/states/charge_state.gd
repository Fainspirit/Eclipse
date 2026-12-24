class_name ChargeState extends AttackState

# Dashes straight ahead until the time is up or something is in the way

@export var speed_factor := 3.5 # Placeholder
@export var seconds := 0.7 # Placeholder

var _way := Vector2.ZERO


func exit(actor: Actor):
	(actor as Enemy).pace = 1.0
	super(actor)


func _strike(enemy: Enemy) -> bool:
	var target := enemy.find_target()
	_way = enemy.global_position.direction_to(target.global_position) if target else enemy.facing
	enemy.pace = speed_factor
	return true


func _go_on(enemy: Enemy, delta: float) -> bool:
	enemy.direction = _way
	var is_stuck := _age > 0.1 and enemy.last_motion.length() < enemy.speed * delta
	return _age < seconds and not is_stuck


func _rest(enemy: Enemy):
	super(enemy)
	enemy.pace = 1.0
