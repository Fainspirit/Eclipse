class_name RetraceSpell extends Spell

# Takes the caster back to where she came into the area, such as the door of a dungeon


func _affect_body(spell_cast: SpellCast, body: Body):
	spell_cast.space.way_back_wanted.emit(body)
