class_name ConjureSpell extends Spell

# Creates something: under the caster, or ahead of it

@export var scene: PackedScene
@export var seconds := 0.0 # 0: until replaced. Placeholder
@export var drop := 0.0 # Pixels it falls from
@export var width := 1 # Tiles, sideways
@export var needs: Array[Space.Ground] = [] # Empty: any ground


func cast(spell_cast: SpellCast):
	var created: Array[Body] = []
	var middle := spell_cast.cell_ahead(0 if aim == Aim.SELF else 1)
	for i in width:
		var cell := middle + Vector2i(spell_cast.direction.orthogonal()) * (i - width / 2)
		var body := _create(spell_cast, cell)
		if body: created.append(body)
	if not created: return
	spell_cast.book.set_creation(self, _remove.bind(created))


# Null when there is no place for it
func _create(spell_cast: SpellCast, cell: Vector2i) -> Body:
	var space := spell_cast.space
	if not space.has_cell(cell) or (needs and space.ground_at(cell) not in needs): return null
	var body: Body = scene.instantiate()
	body.position = space.center_of(cell) - space.global_position
	if aim == Aim.SELF: body.position = spell_cast.caster.global_position - space.global_position
	var area := Rect2(space.global_position + body.position - body.footprint / 2, body.footprint)
	var height := spell_cast.caster.elevation + drop
	if drop == 0.0: height = space.surface_under(body, area, height).height
	if space.is_blocked(body, area, height):
		body.free()
		return null
	if seconds > 0.0: body.seconds_left = seconds
	space.admit(body, height)
	SpellFlash.show_at(space, body.global_position, height, tint)
	return body


func _remove(created: Array):
	for body: Variant in created:
		if is_instance_valid(body): body.queue_free()
