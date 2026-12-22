class_name StatusSpell extends Spell

# Puts a status on whatever it reaches

@export var status: StatusData
@export var is_for_enemies_only := false


func _affect_body(_spell_cast: SpellCast, body: Body):
	if is_for_enemies_only and body is not Actor: return
	body.add_status(status)
