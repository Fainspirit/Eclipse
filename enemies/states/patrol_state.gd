class_name PatrolState extends State

# Walks the enemy's route in a loop, watching what is ahead. Without a route it stands and looks around

@export var spotted_state: State # When it sees the target. Without one it goes on
@export var sight_distance := 160.0 # Pixels, placeholder
@export var sight_angle := 35.0 # Degrees to each side, placeholder
@export var pause_seconds := 0.6 # At each point of the route, placeholder
@export var look_seconds := 2.0 # Without a route, before it turns, placeholder

const STUCK_SECONDS = 1.0 # Then it goes on to the next point

var _points: PackedVector2Array # Global, the start first. Filled when it starts
var _next := 1 # The start is the first point
var _wait_left := 0.0
var _stuck := 0.0


func enter(actor: Actor):
	_wait_left = 0.0 if (actor as Enemy).route else look_seconds
	_stuck = 0.0
	if _points: return
	_points.append(actor.global_position)
	for cell in (actor as Enemy).route: _points.append(actor.global_position + cell * Space.TILE)


func exit(actor: Actor):
	actor.direction = Vector2.ZERO


func tick(actor: Actor, delta: float):
	var enemy := actor as Enemy
	var target := enemy.find_target()
	if target and enemy.sees(target, sight_distance, deg_to_rad(sight_angle)):
		enemy.notice(target)
		if spotted_state:
			finished.emit(spotted_state)
			return
	_wait_left -= delta
	if _points.size() < 2: _look_around(enemy)
	elif _wait_left > 0.0: enemy.direction = Vector2.ZERO
	else: _walk(enemy, delta)


func _look_around(enemy: Enemy):
	enemy.direction = Vector2.ZERO
	if _wait_left > 0.0: return
	_wait_left = look_seconds
	enemy.facing = Vector2(-enemy.facing.y, enemy.facing.x)


func _walk(enemy: Enemy, delta: float):
	var goal := _points[_next]
	var step := enemy.speed * delta
	_stuck = _stuck + delta if enemy.direction != Vector2.ZERO and enemy.last_motion.length() < step / 2.0 else 0.0
	if enemy.global_position.distance_to(goal) <= step * 2.0 or _stuck > STUCK_SECONDS:
		_next = (_next + 1) % _points.size()
		_stuck = 0.0
		_wait_left = pause_seconds
		enemy.direction = Vector2.ZERO
		return
	enemy.direction = enemy.global_position.direction_to(goal)
	enemy.face(goal)
