class_name Hitbox extends Area2D

# Hurts the hurtboxes it touches; its collision layer decides whose. Victims are pushed away
# from its position, so to push from elsewhere, offset the shape instead of the hitbox

const TALLNESS = 14.0 # Pixels

@export var attack: AttackData
@export var is_active := true: set = _set_active

var elevation := 0.0 # Set by the owner
var element := Element.Kind.NONE


func _ready() -> void:
	_set_active(is_active)


# Switches the shapes, so an area that moved while inactive has no outdated overlaps
func _set_active(value: bool):
	is_active = value
	for child in get_children():
		if child is CollisionShape2D: child.set_deferred(&"disabled", not value)
