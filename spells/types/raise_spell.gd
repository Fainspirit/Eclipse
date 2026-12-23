class_name RaiseSpell extends Spell

# Raises a pillar ahead, with whatever stands there except the caster. Cast at the pillar, it
# sinks back

const UNMOVABLE = [Space.Ground.WALL, Space.Ground.STAIRS]
const FURTHEST = 2 # Tiles ahead, when the caster stands in the way of the first

@export var scene: PackedScene


func cast(spell_cast: SpellCast):
	var space := spell_cast.space
	for i in range(1, FURTHEST + 1):
		var cell := spell_cast.cell_ahead(i)
		if not space.has_cell(cell) or space.ground_at(cell) in UNMOVABLE: return
		if cell in space.cells_in(spell_cast.caster.bounds()): continue
		if _has_pillar(space, cell):
			spell_cast.book.clear_creation(self)
			return
		if space.height_at(cell) > spell_cast.caster.elevation + Space.STEP: return
		_raise(spell_cast, cell)
		return


func _has_pillar(space: Space, cell: Vector2i) -> bool:
	return space.bodies.any(func(body: Body) -> bool: return body is Pillar and space.cell_at(body.global_position) == cell)


func _raise(spell_cast: SpellCast, cell: Vector2i):
	var space := spell_cast.space
	var pillar: Pillar = scene.instantiate()
	pillar.position = space.center_of(cell) - space.global_position
	spell_cast.book.set_creation(self, _sink.bind(pillar))
	space.admit(pillar, space.height_at(cell))
	show_hit(space, pillar.global_position, pillar.elevation)


func _sink(pillar: Variant):
	if is_instance_valid(pillar): pillar.sink()
