class_name CarrySpell extends Spell

# Lifts something over the caster's head. Casting again throws it

const THROW_SPEED = 240.0 # Pixels per second, placeholder
const THROW_RISE = 60.0 # Pixels per second, placeholder


func cast(spell_cast: SpellCast):
	var caster := spell_cast.caster
	if is_instance_valid(caster.carrying): caster.throw(spell_cast.direction * THROW_SPEED, THROW_RISE)
	else: super(spell_cast)


func _affect_body(spell_cast: SpellCast, body: Body):
	if body.is_fixed or body.weight() == Body.Weight.HEAVY: return
	var caster := spell_cast.caster
	caster.pick_up(body)
	spell_cast.book.set_creation(self, func(): if is_instance_valid(caster): caster.throw(Vector2.ZERO, 0.0))
