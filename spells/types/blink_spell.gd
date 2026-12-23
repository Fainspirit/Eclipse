class_name BlinkSpell extends Spell

# Moves the caster to the furthest safe place ahead, past anything in between


func cast(spell_cast: SpellCast):
	var caster := spell_cast.caster
	var space := spell_cast.space
	for i in range(int(reach / Space.TILE), 0, -1):
		var area := caster.bounds()
		area.position += spell_cast.direction * i * Space.TILE
		var cell := space.cell_at(area.get_center())
		if not space.has_cell(cell) or space.ground_at(cell) in [Space.Ground.WATER, Space.Ground.PIT]: continue
		if space.is_blocked(caster, area, caster.elevation): continue
		show_hit(space, caster.global_position, caster.elevation)
		caster.teleport(area.get_center(), caster.elevation)
		show_hit(space, caster.global_position, caster.elevation)
		return
