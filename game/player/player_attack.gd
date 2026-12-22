extends State

@export var mover: Mover
@export var weapon: MeleeWeapon

func enter() -> void:
	mover.direction = Vector2.ZERO
	weapon.swing(mover.facing)

func tick(_delta: float) -> void:
	if not weapon.is_swinging(): machine.go(&"Walk")
