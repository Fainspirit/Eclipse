class_name EruptSpell extends Spell

# Throws up what is under the ground


func _affect_cell(spell_cast: SpellCast, cell: Vector2i):
	var space := spell_cast.space
	for body in space.bodies_buried_at(cell):
		body.unearth()
		SpellFlash.show_at(space, body.global_position, body.elevation, tint)
