class_name LeapState extends AttackState

# Jumps at the target, never into water or a pit. May throw shots around where it lands

@export var rise := 210.0 # Pixels per second. Too little to get up a level
@export var speed_factor := 3.0 # Placeholder
@export var shot: ShotData # Nothing without one
@export var count := 8


func exit(actor: Actor):
	(actor as Enemy).pace = 1.0
	super(actor)


func _strike(enemy: Enemy) -> bool:
	Sound.play(&"jump")
	var target := enemy.find_target()
	enemy.pace = speed_factor
	enemy.is_grounded = false
	enemy.rise_speed = rise
	enemy.direction = enemy.global_position.direction_to(target.global_position) if target else enemy.facing
	return true


func _go_on(enemy: Enemy, delta: float) -> bool:
	if enemy.is_grounded and _age > 0.1:
		if shot: enemy.fire(shot, count, TAU)
		return false
	if not enemy.is_safe_ahead(enemy.direction * enemy.speed * enemy.pace * delta): enemy.direction = Vector2.ZERO
	return true


func _rest(enemy: Enemy):
	super(enemy)
	enemy.pace = 1.0
