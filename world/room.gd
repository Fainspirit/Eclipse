class_name Room extends Node2D

# One screen or more of the world, with its origin at the top left. Its edges stop bodies that
# collide with the "room_edge" layer

const EDGE_LAYER = 2 # Bit value of "room_edge"
const EDGE_WIDTH = 16.0 # Pixels

@export var size := Vector2(320, 160) # Pixels


func _ready() -> void:
	var edges := StaticBody2D.new()
	edges.collision_layer = EDGE_LAYER
	edges.collision_mask = 0
	var outside := Rect2(Vector2.ZERO, size).grow(EDGE_WIDTH)
	var across := Vector2(outside.size.x, EDGE_WIDTH)
	var along := Vector2(EDGE_WIDTH, outside.size.y)
	_add_edge(edges, Rect2(outside.position, across))
	_add_edge(edges, Rect2(Vector2(-EDGE_WIDTH, size.y), across))
	_add_edge(edges, Rect2(outside.position, along))
	_add_edge(edges, Rect2(Vector2(size.x, -EDGE_WIDTH), along))
	add_child(edges)


func bounds() -> Rect2:
	return Rect2(global_position, size)


func set_running(is_running: bool):
	process_mode = PROCESS_MODE_INHERIT if is_running else PROCESS_MODE_DISABLED


func _add_edge(edges: StaticBody2D, area: Rect2):
	var shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = area.size
	shape.shape = rectangle
	shape.position = area.get_center()
	edges.add_child(shape)
