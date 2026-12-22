class_name Hurtbox
extends Area2D
## Takes hits from hitboxes, including ones it keeps touching once invulnerability ends.

signal hit(attack: AttackData)

@export var health: Health
@export var mover: Mover ## Optional: gets knocked back
@export var invulnerable_time := 0.4 ## Seconds; keep it longer than a swing, or one swing hits twice

var _invulnerable_left := 0.0

func is_invulnerable() -> bool:
	return _invulnerable_left > 0.0

func _physics_process(delta: float) -> void:
	_invulnerable_left = maxf(0.0, _invulnerable_left - delta)
	if is_invulnerable() or health.current <= 0: return
	for area in get_overlapping_areas():
		var hitbox := area as Hitbox
		if hitbox == null or not hitbox.active: continue
		_take_hit(hitbox)
		return

func _take_hit(hitbox: Hitbox) -> void:
	_invulnerable_left = invulnerable_time
	if mover: mover.push(hitbox.push_origin().direction_to(global_position) * hitbox.attack.knockback)
	hit.emit(hitbox.attack)
	health.damage(hitbox.attack.damage)
