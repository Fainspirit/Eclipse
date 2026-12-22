class_name StateMachine
extends Node
## Runs one child State at a time, starting with the first. Place it above the Mover, so
## decisions take effect in the same tick.

var current: State

func _ready() -> void:
	for child: State in get_children(): child.machine = self
	await owner.ready # states may use any part of the actor
	go(get_child(0).name)

func go(state_name: StringName) -> void:
	if current: current.exit()
	current = get_node(NodePath(state_name))
	current.enter()

func _physics_process(delta: float) -> void:
	if current: current.tick(delta)
