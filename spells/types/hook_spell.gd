class_name HookSpell extends Spell

# Pulls the caster to walls and to things that won't move, and everything else to the caster

const GAP = 28.0 # Pixels left between the two


func _affect_body(spell_cast: SpellCast, body: Body):
	var caster := spell_cast.caster
	var gap := spell_cast.direction * GAP
	if body.is_fixed or body.weight() == Body.Weight.HEAVY: caster.fly_to(body.global_position - gap, body.elevation)
	else: body.fly_to(caster.global_position + gap, caster.elevation)


func _affect_cell(spell_cast: SpellCast, cell: Vector2i):
	if not spell_cast.hit_wall: return
	var caster := spell_cast.caster
	var along := (spell_cast.space.center_of(cell) - caster.global_position).dot(spell_cast.direction)
	caster.fly_to(caster.global_position + spell_cast.direction * (along - GAP), caster.elevation)
