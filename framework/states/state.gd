class_name State
extends Node
## One thing an actor can be doing. Change with machine.go(&"NodeName").

var machine: StateMachine

func enter() -> void: pass
func exit() -> void: pass
func tick(_delta: float) -> void: pass
