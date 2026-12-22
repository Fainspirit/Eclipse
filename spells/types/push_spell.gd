class_name PushSpell extends Spell

# Shoves things away, or pulls them closer

@export var push_speed := 260.0 # Pixels per second, placeholder
@export var strength := Body.Weight.NORMAL # The heaviest things it moves
@export var is_pull := false
@export var is_for_metal_only := false


func _affect_body(spell_cast: SpellCast, body: Body):
	if is_for_metal_only and not body.is_metal: return
	var way := spell_cast.direction
	if aim == Aim.AROUND: way = spell_cast.caster.global_position.direction_to(body.global_position)
	body.push(way * push_speed * (-1.0 if is_pull else 1.0), strength)
