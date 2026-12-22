@abstract class_name State extends Node

# Base for one thing an actor can be doing. The actor is passed in, so a state never has to
# reach for its parent

@warning_ignore("unused_signal") # Emitted by subclasses
signal finished(next: State)


# Hook: the actor starts doing this
func enter(_actor: Actor):
	pass


# Hook: the actor stops doing this
func exit(_actor: Actor):
	pass


# Hook: every physics tick in between
func tick(_actor: Actor, _delta: float):
	pass
