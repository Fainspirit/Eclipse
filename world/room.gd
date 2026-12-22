class_name Room
extends Node2D
## One screen or more of the world, with its origin at the top left. Only runs while the
## player is in it. Its edges stop bodies that collide with the "room_edge" layer.

const EDGE_LAYER := 2 # bit value of "room_edge"
const EDGE_WIDTH := 16.0

@export var size := Vector2(320, 160)

func _ready() -> void:
	var edges := StaticBody2D.new()
	edges.collision_layer = EDGE_LAYER
	edges.collision_mask = 0
	var w := EDGE_WIDTH
	for rect: Rect2 in [
		Rect2(-w, -w, size.x + 2 * w, w), Rect2(-w, size.y, size.x + 2 * w, w),
		Rect2(-w, 0, w, size.y), Rect2(size.x, 0, w, size.y),
	]:
		var shape := CollisionShape2D.new()
		shape.shape = RectangleShape2D.new()
		shape.shape.size = rect.size
		shape.position = rect.get_center()
		edges.add_child(shape)
	add_child(edges)

func bounds() -> Rect2:
	return Rect2(global_position, size)

func set_running(running: bool) -> void:
	process_mode = PROCESS_MODE_INHERIT if running else PROCESS_MODE_DISABLED
