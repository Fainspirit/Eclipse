class_name World extends Node2D

# Holds the rooms (direct children) and scrolls between them as the player crosses edges. Only
# the current room runs

signal leaving_room

@export var player: Body
@export var camera: Camera2D # Anchored at the top left
@export var view_size := Vector2(448, 360) # Pixels of the screen that show the world
@export var view_offset := Vector2(96, 0) # Where that part starts, beside the HUD
@export var scroll_time := 0.5 # Seconds, placeholder
@export var climb_speed := 180.0 # Pixels per second the camera follows heights at, placeholder
@export var exit_margin := 16.0 # Pixels from the edge where scrolling starts, so the player never leaves the view
@export var entry_margin := 32.0 # How many pixels inside the new room the player ends up, more than exit_margin

var current_room: Room
var is_scrolling := false

var _seen_elevation := 0.0 # Height the camera is at


func _ready() -> void:
	y_sort_enabled = true
	for child in get_children():
		if child is not Room: continue
		child.set_running(false)
		child.hide()
	current_room = room_at(player.global_position)
	assert(current_room != null, "the player starts outside every room")
	current_room.show()
	current_room.set_running(true)
	current_room.admit(player)
	camera.global_position = _camera_position(current_room, player.global_position)


func _physics_process(delta: float) -> void:
	if is_scrolling: return
	var area := current_room.bounds().grow(-exit_margin)
	var nearest := player.global_position.clamp(area.position, area.end)
	if player.global_position != nearest:
		var next := _room_past_edge(player.global_position, (player.global_position - nearest).sign())
		if next:
			_scroll_to(next)
			return
		player.global_position = nearest
	if player.is_grounded: # So bouncing doesn't shake the view
		_seen_elevation = move_toward(_seen_elevation, player.elevation, climb_speed * delta)
	camera.global_position = _camera_position(current_room, player.global_position)


# Null where there is no room
func room_at(point: Vector2) -> Room:
	for child in get_children():
		if child is Room and child.bounds().has_point(point): return child
	return null


# Null where there is no way on
func _room_past_edge(point: Vector2, side: Vector2) -> Room:
	var beyond := point + side * exit_margin
	var room := room_at(beyond)
	if not room or room == current_room or room.ground_at(room.cell_at(beyond)) == Space.Ground.WALL: return null
	return room


# Player and rooms stand still meanwhile
func _scroll_to(room: Room):
	is_scrolling = true
	leaving_room.emit()
	current_room.set_running(false)
	room.show()
	player.process_mode = PROCESS_MODE_DISABLED
	var inside := room.bounds().grow(-entry_margin)
	var arrival := player.global_position.clamp(inside.position, inside.end)
	var tween := create_tween().set_parallel().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(camera, ^"global_position", _camera_position(room, arrival), scroll_time)
	tween.tween_property(player, ^"global_position", arrival, scroll_time)
	await tween.finished
	current_room.hide() # High ground would stick out into the rooms above
	current_room.bring_back_broken()
	current_room = room
	room.set_running(true)
	room.admit(player)
	player.forget_past()
	player.process_mode = PROCESS_MODE_INHERIT
	is_scrolling = false


# Centered on `focus`, as high up as the player is, where the room is larger than the view
func _camera_position(room: Room, focus: Vector2) -> Vector2:
	var area := room.bounds()
	return (focus - Vector2(0, _seen_elevation) - view_size / 2).clamp(area.position, area.end - view_size).round() - view_offset
