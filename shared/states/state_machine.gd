class_name StateMachine extends Node

# Runs one of its child states at a time and switches when that state reports it is finished

@export var initial: State

var current: State

var _next: State


func _ready() -> void:
	_next = initial
	for child: State in get_children(): child.finished.connect(_on_state_finished)


# Called by the actor. A switch takes effect within the same tick
func tick(actor: Actor, delta: float):
	_switch(actor)
	current.tick(actor, delta)
	_switch(actor)


func start_over():
	_next = initial


func _switch(actor: Actor):
	if not _next: return
	if current: current.exit(actor)
	current = _next
	_next = null
	current.enter(actor)


func _on_state_finished(next: State):
	_next = next
