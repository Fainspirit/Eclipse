class_name Actor extends Body

# Base for anything that walks and gets hit. Each tick its state decides, then the body moves

const ICE_GRIP = 240.0 # Pixels per second its speed can change each second on ice, placeholder
const CORNER_SPEED = 2.0 # Pixels each tick, around a corner
const CORNER_REACH = 12 # Pixels of a corner it slides around

@export var health: Health
@export var hurtbox: Hurtbox
@export var state_machine: StateMachine
@export var speed := 160.0 # Pixels per second, placeholder

var direction := Vector2.ZERO: set = _set_direction # Where it wants to walk
var facing := Vector2.DOWN # Always one of the four directions

var _walking := Vector2.ZERO


func _ready() -> void:
	hurtbox.hit.connect(_on_hit)
	health.died.connect(_on_died)


func hurt(amount: int):
	health.damage(ceili(amount * _status_factor(&"damage_factor")))


# Hook: called once, when health runs out
func _on_died():
	pass


func _decide(delta: float):
	if can_act(): _act(delta)
	else: direction = Vector2.ZERO
	hurtbox.elevation = elevation
	visual.show_facing(facing)
	visual.blink(hurtbox.is_invulnerable())


# Hook: every tick it is free to act
func _act(delta: float):
	state_machine.tick(self, delta)


func _walk_velocity(delta: float) -> Vector2:
	var wanted := direction * speed * _status_factor(&"speed_factor") if can_walk() else Vector2.ZERO
	_walking = _walking.move_toward(wanted, ICE_GRIP * delta) if stands_on(Space.Ground.ICE) else wanted
	return _walking


# The same in the air, so dashing and being hit in mid-air don't carry too far
func _current_push_friction() -> float:
	return push_friction


# Climbs vines, and slips around corners it barely touches
func _on_walk_blocked(walking: Vector2, _delta: float):
	if walking.x != 0.0 and walking.y != 0.0: return
	var ahead := walking.sign()
	var side := Vector2(ahead.y, ahead.x).abs()
	var wall := space.cell_at(global_position + ahead * (footprint.x / 2 + 4.0))
	if space.can_climb(wall) and space.height_at(wall) > elevation:
		_is_climbing = true
		return
	for distance in range(1, CORNER_REACH + 1):
		for way: float in [-1.0, 1.0]:
			if not _can_go(ahead + side * way * distance): continue
			_slide(side * way * CORNER_SPEED)
			return


func _on_hit(attack: AttackData, away: Vector2, element: Element.Kind):
	if health.is_empty(): return
	touch(element)
	for status: StatusData in _statuses.keys():
		if status.ends_on_hit: remove_status(status)
	push(away * attack.knockback)
	hurt(attack.damage)


# Limits the length to 1, so diagonals aren't faster. Facing only changes when the body no
# longer moves that way, so adding a second direction doesn't turn it
func _set_direction(value: Vector2):
	direction = value.limit_length()
	if direction == Vector2.ZERO or direction.dot(facing) > 0.01: return
	if absf(direction.x) > absf(direction.y): facing = Vector2(signf(direction.x), 0)
	else: facing = Vector2(0, signf(direction.y))
