class_name RewindSpell extends Spell

# Puts something back where it was a few seconds ago


func _affect_body(_spell_cast: SpellCast, body: Body):
	body.rewind()
