class_name LevelSpell extends Spell

# Raises or lowers the ground for a while

const UNMOVABLE = [Space.Ground.WALL, Space.Ground.STAIRS]

@export var amount := 1 # Levels
@export var seconds := 8.0 # Placeholder


func _affect_cell(spell_cast: SpellCast, cell: Vector2i):
	if spell_cast.space.ground_at(cell) in UNMOVABLE: return
	spell_cast.book.clear_creation(self)
	spell_cast.book.set_creation(self, spell_cast.space.change_level(cell, amount, seconds))
