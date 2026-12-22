extends State

# One swing of the weapon. Stands still for it, except in the air

@export var walk_state: State
@export var weapon: MeleeWeapon


func enter(actor: Actor):
	if actor.is_grounded: actor.direction = Vector2.ZERO
	(actor as Player).swing_sword()


func tick(_actor: Actor, _delta: float):
	if not weapon.is_swinging(): finished.emit(walk_state)
