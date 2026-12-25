class_name RaiseSpell extends Spell

# Raises a pillar ahead, with whatever stands there except the caster. Cast at the pillar, it
# sinks back. It never goes through anything: what can't go up with the ground stops the spell

const UNMOVABLE = [Space.Ground.WALL, Space.Ground.STAIRS]
const FURTHEST = 2 # Tiles ahead, when the caster stands in the way of the first
const NOWHERE = Vector2i.MAX

@export var scene: PackedScene


func can_cast(spell_cast: SpellCast) -> bool:
	return _goal(spell_cast) != NOWHERE


func cast(spell_cast: SpellCast):
	var cell := _goal(spell_cast)
	if cell == NOWHERE: return
	if _has_pillar(spell_cast.space, cell): spell_cast.book.clear_creation(self)
	else: _raise(spell_cast, cell)


func _goal(spell_cast: SpellCast) -> Vector2i:
	var space := spell_cast.space
	for i in range(1, FURTHEST + 1):
		var cell := spell_cast.cell_ahead(i)
		if not space.has_cell(cell) or space.ground_at(cell) in UNMOVABLE: return NOWHERE
		if cell in space.cells_in(spell_cast.caster.bounds()): continue
		if _has_pillar(space, cell): return cell
		if space.height_at(cell) > spell_cast.caster.elevation + Space.STEP or space.bridge_height(cell) != -INF: return NOWHERE
		return cell if Pillar.fixed_things_at(space, cell) != null else NOWHERE
	return NOWHERE


func _has_pillar(space: Space, cell: Vector2i) -> bool:
	return space.bodies.any(func(body: Body) -> bool: return body is Pillar and space.cell_at(body.global_position) == cell)


func _raise(spell_cast: SpellCast, cell: Vector2i):
	var space := spell_cast.space
	var things: Array[Body] = Pillar.fixed_things_at(space, cell)
	var pillar: Pillar = scene.instantiate()
	pillar.position = space.center_of(cell) - space.global_position
	spell_cast.book.set_creation(self, _sink.bind(pillar))
	space.admit(pillar, space.height_at(cell))
	pillar.lift(things)
	show_hit(space, pillar.global_position, pillar.elevation)


func _sink(pillar: Variant):
	if is_instance_valid(pillar): pillar.sink()
