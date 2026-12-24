class_name GrazeState extends State

# Stands where it is and minds its own business, for animals that only move when a spell makes them


func tick(actor: Actor, _delta: float):
	actor.direction = Vector2.ZERO
