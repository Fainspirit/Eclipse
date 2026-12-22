class_name Hurtbox extends Area2D

# Notices hits, including from hitboxes it keeps touching once invulnerability ends. It only
# reports them; the owner decides what they do

signal hit(attack: AttackData, away: Vector2)

# In seconds, placeholder. Must outlast a swing, or one swing hits twice
@export var invulnerable_time := 0.4

var _invulnerable_left := 0.0


func _physics_process(delta: float) -> void:
	_invulnerable_left = maxf(0.0, _invulnerable_left - delta)
	if is_invulnerable(): return
	for area in get_overlapping_areas():
		var hitbox := area as Hitbox
		if not hitbox or not hitbox.is_active: continue
		_invulnerable_left = invulnerable_time
		hit.emit(hitbox.attack, hitbox.global_position.direction_to(global_position))
		return


func is_invulnerable() -> bool:
	return _invulnerable_left > 0.0
