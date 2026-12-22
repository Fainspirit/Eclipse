extends State

# Stands still for one swing of the weapon

@export var walk_state: State
@export var weapon: MeleeWeapon


func enter(actor: Actor):
	actor.direction = Vector2.ZERO
	weapon.swing(actor.facing)


func tick(_actor: Actor, _delta: float):
	if not weapon.is_swinging(): finished.emit(walk_state)
