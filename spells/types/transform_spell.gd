class_name TransformSpell extends Spell

# Turns the caster into something else until the next cast. Not back while swimming, since she
# would sink

@export var status: StatusData # While it lasts


func _affect_body(_spell_cast: SpellCast, body: Body):
	if not body.has_status(status): body.add_status(status)
	elif not body.is_swimming(): body.remove_status(status)


func cost_now(_book: Spellbook, caster: Actor) -> int:
	return 0 if caster.has_status(status) else cost
