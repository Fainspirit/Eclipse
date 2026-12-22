class_name Hitbox
extends Area2D
## Hurts the hurtboxes it touches. Its collision layer decides whose: see CLAUDE.md.

@export var attack: AttackData
@export var origin: Node2D ## Victims are pushed away from here; the hitbox itself if empty
@export var active := true: set = set_active

func _ready() -> void:
	set_active(active)

## Switches the shapes, so an area that moved while inactive has no outdated overlaps.
func set_active(value: bool) -> void:
	active = value
	for child in get_children():
		if child is CollisionShape2D: child.set_deferred(&"disabled", not value)

func push_origin() -> Vector2:
	return origin.global_position if origin else global_position
