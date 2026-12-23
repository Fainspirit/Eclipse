class_name ConjureSpell extends Spell

# Creates something on the ground of the tile ahead, unless something is in the way

@export var scene: PackedScene


func cast(spell_cast: SpellCast):
	var space := spell_cast.space
	var cell := spell_cast.cell_ahead(1)
	if not space.has_cell(cell): return
	var body: Body = scene.instantiate()
	body.position = space.center_of(cell) - space.global_position
	var area := Rect2(space.center_of(cell) - body.footprint / 2, body.footprint)
	var height := space.surface_under(body, area, spell_cast.caster.elevation).height
	var is_taken := space.bodies_in(area, height, height + body.tallness, spell_cast.caster).any(func(other: Body) -> bool: return other is Actor)
	if is_taken or space.is_blocked(body, area, height):
		body.free()
		return
	spell_cast.book.set_creation(self, _remove.bind(body))
	space.admit(body, height)
	show_hit(space, body.global_position, height)
