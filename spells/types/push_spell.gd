class_name PushSpell extends Spell

# Shoves things away, and can hurt them

@export var push_speed := 520.0 # Pixels per second, placeholder
@export var strength := Body.Weight.NORMAL # The heaviest things it moves
@export var damage := 0


func _affect_body(spell_cast: SpellCast, body: Body):
	var way := spell_cast.direction
	if aim == Aim.AROUND: way = spell_cast.caster.global_position.direction_to(body.global_position)
	body.push(way * push_speed, strength)
	if damage > 0: body.hurt(damage)
