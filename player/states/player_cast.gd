extends State

# Stops for a moment to cast. A hit before the spell comes out cancels it. In the air only
# some spells work, and nothing stops. Without enough mana nothing happens

const WIND_UP = 0.1 # Seconds, placeholder
const SECONDS = 0.25 # Placeholder

@export var walk_state: State
@export var slot := 0

var _age := 0.0
var _has_cast := false


func enter(actor: Actor):
	_age = 0.0
	_has_cast = false
	var spell := _spell_of(actor)
	if not spell or not (actor as Player).can_pay_for(spell): finished.emit(walk_state)
	elif actor.is_grounded:
		actor.direction = Vector2.ZERO
		(actor as Player).is_casting = true
	else:
		if spell.works_in_air: (actor as Player).cast(spell)
		finished.emit(walk_state)


func exit(actor: Actor):
	(actor as Player).is_casting = false


func tick(actor: Actor, delta: float):
	_age += delta
	if not _has_cast and _age >= WIND_UP and not actor.is_pushed():
		_has_cast = true
		(actor as Player).cast(_spell_of(actor))
	if _age >= SECONDS or (actor.is_pushed() and not _has_cast): finished.emit(walk_state)


func _spell_of(actor: Actor) -> Spell:
	return (actor as Player).spellbook.slots[slot]
