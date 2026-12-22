class_name World
extends Node2D
## Holds the rooms (direct children) and scrolls between them as the player crosses edges.

signal room_entered(room: Room)

@export var player: Node2D
@export var camera: Camera2D ## Anchored at the top left
@export var view_size := Vector2(320, 160) ## The part of the screen showing the world
@export var view_offset := Vector2(0, 20) ## Where that part starts, below the HUD
@export var scroll_time := 0.5
@export var entry_margin := 8.0 ## How far inside the new room the player ends up

var current_room: Room
var is_scrolling := false

func _ready() -> void:
	for child in get_children():
		if child is Room: child.set_running(false)
	current_room = room_at(player.global_position)
	assert(current_room != null, "the player starts outside every room")
	current_room.set_running(true)
	camera.global_position = _camera_position(current_room, player.global_position)

func room_at(point: Vector2) -> Room:
	for child in get_children():
		if child is Room and child.bounds().has_point(point): return child
	return null

func _physics_process(_delta: float) -> void:
	if is_scrolling: return
	var pos := player.global_position
	if not current_room.bounds().has_point(pos):
		var next := room_at(pos)
		if next:
			_scroll_to(next)
			return
		player.global_position = pos.clamp(current_room.bounds().position, current_room.bounds().end - Vector2.ONE)
	camera.global_position = _camera_position(current_room, player.global_position)

func _scroll_to(room: Room) -> void:
	is_scrolling = true
	current_room.set_running(false)
	player.process_mode = PROCESS_MODE_DISABLED
	var inside := room.bounds().grow(-entry_margin)
	var arrival := player.global_position.clamp(inside.position, inside.end)
	var tween := create_tween().set_parallel().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(camera, ^"global_position", _camera_position(room, arrival), scroll_time)
	tween.tween_property(player, ^"global_position", arrival, scroll_time)
	await tween.finished
	current_room = room
	room.set_running(true)
	player.process_mode = PROCESS_MODE_INHERIT
	is_scrolling = false
	room_entered.emit(room)

## Centered on `focus` where the room is larger than the view.
func _camera_position(room: Room, focus: Vector2) -> Vector2:
	var b := room.bounds()
	return (focus - view_size / 2).clamp(b.position, b.end - view_size).round() - view_offset
