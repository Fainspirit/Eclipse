class_name RecallSpell extends Spell

# Marks a place. Casting again returns there


func _affect_body(spell_cast: SpellCast, body: Body):
	var mark: Variant = spell_cast.book.mark_of(self)
	if mark == null:
		spell_cast.book.set_mark(self, Vector3(body.global_position.x, body.global_position.y, body.elevation))
		return
	spell_cast.book.remove_mark(self)
	body.teleport(Vector2(mark.x, mark.y), mark.z)
