class_name TieSpell extends Spell

# Ties two things together, one cast for each. Moving one then drags the other


func _affect_body(spell_cast: SpellCast, body: Body):
	var first: Variant = spell_cast.book.mark_of(self)
	if not is_instance_valid(first) or first == body:
		spell_cast.book.clear_creation(self)
		spell_cast.book.set_mark(self, body)
		return
	spell_cast.book.set_creation(self, _untie.bind(first, body))
	first.tied_to = body
	body.tied_to = first


func _untie(first: Variant, second: Variant):
	if is_instance_valid(first): first.tied_to = null
	if is_instance_valid(second): second.tied_to = null
