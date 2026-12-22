class_name VineBridgeSpell extends Spell

# Grows a bridge ahead to the next ground of the same height. Burns


func cast(spell_cast: SpellCast):
	var space := spell_cast.space
	var level := roundi(spell_cast.caster.elevation / Space.TILE)
	var cells: Array[Vector2i] = []
	for i in range(1, ceili(reach / Space.TILE) + 1):
		var cell := spell_cast.cell_ahead(i)
		if not space.has_cell(cell) or space.ground_at(cell) == Space.Ground.WALL or space.level_at(cell) > level: return
		if _is_ground(space, cell) and space.level_at(cell) == level: break
		cells.append(cell)
		if i == ceili(reach / Space.TILE): return
	if not cells: return
	spell_cast.book.set_creation(self, _remove.bind(space, cells))
	for cell in cells: space.set_bridge(cell, level, true)


func _is_ground(space: Space, cell: Vector2i) -> bool:
	return space.ground_at(cell) not in [Space.Ground.WATER, Space.Ground.PIT]


func _remove(space: Variant, cells: Array[Vector2i]):
	if not is_instance_valid(space): return
	for cell in cells: space.set_bridge(cell, Space.NO_BRIDGE)
