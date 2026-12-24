class_name MagnetSpell extends Spell

# Pulls metal closer, and pushes it away with the next cast. Metal that won't move pulls or
# pushes the caster instead; of several, the closest one does

const PULL_TINT = Color("5ab0ff")
const PUSH_TINT = Color("ff6a6a")
const GAP = 28.0 # Pixels left between the two
const PUSH_DISTANCE = 128.0 # Pixels the caster is pushed, placeholder
const REACHED_HEIGHT = 16.0 # Pixels up or down, so it never leads up

@export var push_speed := 520.0 # Pixels per second, placeholder


func cast(spell_cast: SpellCast):
	var caster := spell_cast.caster
	var is_pull: bool = spell_cast.book.mark_of(self) != true
	spell_cast.book.set_mark(self, is_pull)
	SpellRing.show_at(spell_cast.space, caster.global_position, caster.elevation, PULL_TINT if is_pull else PUSH_TINT, reach, is_pull)
	var anchor: Body = null
	for body in spell_cast.space.bodies.duplicate():
		if body == caster or not body.is_metal or not body.is_reachable(): continue
		var distance: float = body.global_position.distance_to(caster.global_position)
		if distance > reach or absf(body.elevation - caster.elevation) > REACHED_HEIGHT: continue
		if body.is_fixed or body.weight() == Body.Weight.HEAVY:
			show_hit(spell_cast.space, body.global_position, body.elevation)
			if not anchor or distance < anchor.global_position.distance_to(caster.global_position): anchor = body
			continue
		show_hit(spell_cast.space, body.global_position, body.elevation)
		var way := caster.global_position.direction_to(body.global_position)
		if is_pull: body.fly_to(caster.global_position + way * GAP, caster.elevation)
		else: body.push(way * push_speed)
	if not anchor: return
	var away := anchor.global_position.direction_to(caster.global_position)
	if is_pull: caster.fly_to(anchor.global_position + away * GAP, caster.elevation)
	else: caster.fly_to(caster.global_position + away * PUSH_DISTANCE, caster.elevation)


func cost_now(book: Spellbook, _caster: Actor) -> int:
	return 0 if book.mark_of(self) == true else cost
