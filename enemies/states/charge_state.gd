class_name ChargeState extends AttackState

# Dashes straight ahead until the time is up or something is in the way. Running into something solid of metal, such as
# an iron pillar, can cost it: see crash_status

@export var speed_factor := 3.5 # Placeholder
@export var seconds := 0.7 # Placeholder
@export var crash_status: StatusData # What it gets from running into metal, such as a stun. Nothing without one

const CRASH_REACH = 6.0 # Pixels ahead that count as what it ran into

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
	if is_stuck and crash_status and _is_metal_ahead(enemy):
		_rest(enemy) # First, so it rests once it can act again
		enemy.add_status(crash_status)
		Sound.play(&"clang")
		return true
	return _age < seconds and not is_stuck


func _rest(enemy: Enemy):
	super(enemy)
	enemy.pace = 1.0


func _is_metal_ahead(enemy: Enemy) -> bool:
	var area := enemy.bounds()
	area.position += _way * CRASH_REACH
	return enemy.space.bodies_in(area, enemy.elevation, enemy.top(), enemy).any(func(body: Body) -> bool: return body.is_metal and body.is_solid())
