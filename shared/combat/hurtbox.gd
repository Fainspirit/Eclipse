class_name Hurtbox extends Area2D

# Notices hits, including from hitboxes it keeps touching once invulnerability ends. It only
# reports them; the owner decides what they do

signal hit(attack: AttackData, away: Vector2, element: Element.Kind)

const TALLNESS = 28.0 # Pixels

# In seconds, placeholder. Must outlast a swing, or one swing hits twice
@export var invulnerable_time := 0.4
@export var own_hitbox: Hitbox # Never hurts its owner

var elevation := 0.0 # Set by the owner
var is_dodging := false # Set by the owner. Hits pass by without a trace

var _invulnerable_left := 0.0


func _physics_process(delta: float) -> void:
	_invulnerable_left = maxf(0.0, _invulnerable_left - delta)
	if is_invulnerable() or is_dodging: return
	for area in get_overlapping_areas():
		var hitbox := area as Hitbox
		if not hitbox or hitbox == own_hitbox or not hitbox.is_active: continue
		if hitbox.elevation >= elevation + TALLNESS or elevation >= hitbox.elevation + Hitbox.TALLNESS: continue
		_invulnerable_left = invulnerable_time
		hit.emit(hitbox.attack, hitbox.global_position.direction_to(global_position), hitbox.element)
		return


func is_invulnerable() -> bool:
	return _invulnerable_left > 0.0
