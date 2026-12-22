class_name VineLadderSpell extends Spell

# Covers a cliff with vines, which can be climbed by walking into them. Burns


func _affect_cell(spell_cast: SpellCast, cell: Vector2i):
	var space := spell_cast.space
	if space.ground_at(cell) == Space.Ground.WALL or space.height_at(cell) <= spell_cast.caster.elevation: return
	spell_cast.book.set_creation(self, func(): if is_instance_valid(space): space.set_vine(cell, false))
	space.set_vine(cell, true)
