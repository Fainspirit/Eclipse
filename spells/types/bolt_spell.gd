class_name BoltSpell extends Spell

# Shocks something, then jumps on to metal and wet things nearby

const JUMP_DISTANCE = 96.0 # Pixels, placeholder
const SLACK = 1.0 # Pixels, so what stands exactly three tiles away is reached though pushes aren't exact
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
		if current != body:
			current.touch(element)
			show_hit(spell_cast.space, current.global_position, current.elevation)
		for other in spell_cast.space.bodies:
			if other in reached or other == spell_cast.caster or not other.is_reachable(): continue
			if other.global_position.distance_to(current.global_position) > JUMP_DISTANCE + SLACK: continue
			if other.is_conductive(): reached.append(other)
