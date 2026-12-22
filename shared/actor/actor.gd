class_name Actor extends CharacterBody2D

# Base for anything that walks and gets hit. It runs its parts in a fixed order each tick:
# the state decides, then the body moves, then the sprite follows

@export var health: Health
@export var hurtbox: Hurtbox
@export var state_machine: StateMachine
@export var sprite: ActorSprite
@export var speed := 80.0 # Pixels per second, placeholder
@export var push_friction := 800.0 # Pixels per second lost each second, placeholder

var direction := Vector2.ZERO: set = _set_direction # Where it wants to walk
var facing := Vector2.DOWN # Always one of the four directions

var _push := Vector2.ZERO


func _ready() -> void:
	hurtbox.hit.connect(_on_hit)
	health.died.connect(_on_died)


func _physics_process(delta: float) -> void:
	state_machine.tick(self, delta)
	velocity = _push if is_pushed() else direction * speed
	_push = _push.move_toward(Vector2.ZERO, push_friction * delta)
	move_and_slide()
	sprite.show_facing(facing)
	sprite.blink(hurtbox.is_invulnerable())


# Slides the body until friction stops it. Overrides walking meanwhile
func push(push_velocity: Vector2):
	_push = push_velocity


func is_pushed() -> bool:
	return _push != Vector2.ZERO


# Hook: called once, when health runs out
func _on_died():
	pass


func _on_hit(attack: AttackData, away: Vector2):
	if health.is_empty(): return
	push(away * attack.knockback)
	health.damage(attack.damage)


# Limits the length to 1, so diagonals aren't faster. Facing only changes when the body no
# longer moves that way, so adding a second direction doesn't turn it
func _set_direction(value: Vector2):
	direction = value.limit_length()
	if direction == Vector2.ZERO or direction.dot(facing) > 0.01: return
	if absf(direction.x) > absf(direction.y): facing = Vector2(signf(direction.x), 0)
	else: facing = Vector2(0, signf(direction.y))
