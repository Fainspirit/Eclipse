class_name BindSpell extends Spell

# Something copies the caster's movement at the same distance, until the next cast

@export var status: StatusData # While it lasts


func cast(spell_cast: SpellCast):
	var was_bound: bool = spell_cast.book.has_creation(self)
	spell_cast.book.clear_creation(self)
	if not was_bound: super(spell_cast)


func _affect_body(spell_cast: SpellCast, body: Body):
	if body.is_fixed: return
	body.add_status(status)
	body.bind_to(spell_cast.caster)
	spell_cast.book.set_creation(self, _release.bind(body))


func _release(body: Variant):
	if not is_instance_valid(body): return
	body.bind_to(null)
	body.remove_status(status)
