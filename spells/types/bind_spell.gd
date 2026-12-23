class_name BindSpell extends Spell

# Something copies the caster's movement at the same distance, until the next cast. Stuck, it
# holds the caster back. Only magic, such as Blink, gets far enough away to break the bond

@export var status: StatusData # While it lasts
@export var length := 160.0 # Pixels it can get away from the caster. More than `reach`


func cast(spell_cast: SpellCast):
	var was_bound: bool = spell_cast.book.has_creation(self)
	spell_cast.book.clear_creation(self)
	if not was_bound: super(spell_cast)


func _affect_body(spell_cast: SpellCast, body: Body):
	if body.is_fixed: return
	body.add_status(status)
	var end := spell_cast.book.clear_creation.bind(self)
	spell_cast.book.set_creation(self, _release.bind(body, end))
	body.bind_to(spell_cast.caster, length)
	body.bond_broken.connect(end)


func _release(body: Variant, end: Callable):
	if not is_instance_valid(body): return
	body.bond_broken.disconnect(end)
	body.bind_to(null)
	body.remove_status(status)
