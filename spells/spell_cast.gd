class_name SpellCast extends RefCounted

# One use of a spell: who cast it, where, and which way

var caster: Actor
var book: Spellbook
var space: Space
var direction: Vector2
var hit_wall := false # Whether the bolt was stopped by the ground


func _init(casting_actor: Actor, spellbook: Spellbook) -> void:
	caster = casting_actor
	book = spellbook
	space = caster.space
	direction = caster.facing


func cell_ahead(distance: int) -> Vector2i:
	return space.cell_at(caster.global_position) + Vector2i(direction) * distance
