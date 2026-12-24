class_name RecallSpell extends Spell

# Marks a place. Casting again returns there

@export var mark_effect: Texture2D # On the marked place


func _affect_body(spell_cast: SpellCast, body: Body):
	var space := spell_cast.space
	var mark: Variant = spell_cast.book.mark_of(self)
	if mark == null:
		var picture := Effect.play_on(space, mark_effect, body.global_position, body.elevation)
		spell_cast.book.set_creation(self, _remove.bind(picture))
		spell_cast.book.set_mark(self, Vector3(body.global_position.x, body.global_position.y, body.elevation))
		return
	spell_cast.book.clear_creation(self)
	show_hit(space, body.global_position, body.elevation)
	body.teleport(Vector2(mark.x, mark.y), mark.z)


func cost_now(book: Spellbook, _caster: Actor) -> int:
	return 0 if book.mark_of(self) != null else cost
