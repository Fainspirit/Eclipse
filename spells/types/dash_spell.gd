class_name DashSpell extends Spell

# Rushes the caster forward

const SPEED = 660.0 # Pixels per second, placeholder


func _affect_body(spell_cast: SpellCast, body: Body):
	body.push(spell_cast.direction * SPEED, Body.Weight.HEAVY)
