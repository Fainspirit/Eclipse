class_name SwapSpell extends Spell

# Trades places with something


func _affect_body(spell_cast: SpellCast, body: Body):
	if body.is_fixed: return
	var caster := spell_cast.caster
	var point := caster.global_position
	var height := caster.elevation
	caster.teleport(body.global_position, body.elevation)
	body.teleport(point, height)
	show_hit(spell_cast.space, point, height)
