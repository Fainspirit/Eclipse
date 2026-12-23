extends State

# Rolls two tiles ahead, across gaps and past attacks. Never up

@export var walk_state: State


func enter(actor: Actor):
	(actor as Player).roll()


func tick(actor: Actor, _delta: float):
	if not (actor as Player).is_rolling(): finished.emit(walk_state)
