class_name SparkSpell extends Spell

# Shocks something, then jumps on to metal and wet things nearby

const JUMP_DISTANCE = 96.0 # Pixels, placeholder
const DAMAGE = 1 # Placeholder

@export var shock: StatusData


func _affect_body(spell_cast: SpellCast, body: Body):
	var reached: Array[Body] = [body]
	var next := 0
	while next < reached.size():
		var current := reached[next]
		next += 1
		current.add_status(shock)
		current.hurt(DAMAGE)
		if current != body: current.touch(element)
		SpellFlash.show_at(spell_cast.space, current.global_position, current.elevation, tint)
		for other in spell_cast.space.bodies:
			if other in reached or other == spell_cast.caster or not other.can_be_targeted: continue
			if other.global_position.distance_to(current.global_position) > JUMP_DISTANCE: continue
			if other.is_metal or other.stands_on(Space.Ground.PUDDLE): reached.append(other)
