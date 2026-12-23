class_name ConjureSpell extends Spell

# Creates something in the tile ahead

@export var scene: PackedScene
@export var drop := 0.0 # Pixels it falls from


func cast(spell_cast: SpellCast):
	var space := spell_cast.space
	var cell := spell_cast.cell_ahead(1)
	if not space.has_cell(cell): return
	var body: Body = scene.instantiate()
	body.position = space.center_of(cell) - space.global_position
	var height := spell_cast.caster.elevation + drop
	if space.is_blocked(body, Rect2(space.center_of(cell) - body.footprint / 2, body.footprint), height):
		body.free()
		return
	spell_cast.book.set_creation(self, func(): if is_instance_valid(body): body.queue_free())
	space.admit(body, height)
	SpellFlash.show_at(space, body.global_position, height, tint)
