class_name GroundSpell extends Spell

# Turns one kind of ground into another for a while

@export var from: Array[Space.Ground] = []
@export var to := Space.Ground.FLOOR
@export var seconds := 8.0 # Placeholder


func cast(spell_cast: SpellCast):
	spell_cast.book.clear_creation(self)
	var undos: Array[Callable] = []
	spell_cast.book.set_mark(self, undos)
	super(spell_cast)
	spell_cast.book.set_creation(self, func(): for undo in undos: undo.call())


func _affect_cell(spell_cast: SpellCast, cell: Vector2i):
	if spell_cast.space.ground_at(cell) not in from: return
	var undos: Array[Callable] = spell_cast.book.mark_of(self)
	undos.append(spell_cast.space.change_ground(cell, to, seconds))
