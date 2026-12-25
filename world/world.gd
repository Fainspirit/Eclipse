class_name World extends Node2D

# Holds the rooms (direct children) and scrolls between them as the player crosses edges. Entrances
# lead to rooms anywhere. Only the current room runs. Rooms made from blueprints are only made once something
# needs them (`room_named`, `find`), together with those whose bodies are tied to theirs

signal leaving_room
signal boss_met(boss: Boss)
signal found(words: String) # Something for a quest
signal boss_fell
signal area_entered(room: Room) # Another area than the one she was in
signal room_made(room: Room) # From a blueprint, with what was saved of it

const ARRIVAL_REACH = 32 # Pixels she can be moved so she doesn't arrive in something solid
const ARRIVAL_STEP = 4
const FADE_SECONDS = 0.2 # Each way through an entrance, placeholder

@export var player: Player
@export var camera: Camera2D # Anchored at the top left
@export var view_size := Vector2(480, 360) # Pixels
@export var scroll_time := 0.5 # Seconds, placeholder
@export var climb_speed := 180.0 # Pixels per second the camera follows heights at, placeholder
@export var exit_margin := 16.0 # Pixels from the edge where scrolling starts, so the player never leaves the view
@export var entry_margin := 32.0 # How many pixels inside the new room the player ends up, more than exit_margin

var current_room: Room: set = _set_current_room
var is_scrolling := false
var home := Vector3.ZERO # Where the player started, for going back there: x, y, height

var _waiting: Dictionary[StringName, RoomBlueprint] = {} # Rooms nothing has needed yet
var _tied: Dictionary[StringName, Array] = {} # Names of the rooms each one is tied to, both ways
var _saved: Dictionary[StringName, Dictionary] = {} # What was saved of rooms that wait
var _was_loaded := false
var _seen: Dictionary[StringName, bool] = {} # Rooms she has been to
var _area_entry := Vector3.INF # Where she came into the area
var _land_entry := Vector3.INF # Where she came into the land, for Retrace
var _entry := Vector3.INF # Where the player came into the room: x, y, height

var _seen_elevation := 0.0 # Height the camera is at


func _ready() -> void:
	y_sort_enabled = true
	for child in get_children():
		if child is not Room: continue
		child.set_running(false)
		child.hide()
		_connect(child)
	current_room = room_at(player.global_position)
	assert(current_room != null, "the player starts outside every room")
	current_room.appear()
	current_room.set_running(true)
	current_room.admit(player)
	_entry = _place_of_player()
	home = _entry
	_area_entry = _entry
	_land_entry = _entry
	camera.global_position = _camera_position(current_room, player.global_position)


func _physics_process(delta: float) -> void:
	if is_scrolling: return
	var area := current_room.bounds().grow(-exit_margin)
	var nearest := player.global_position.clamp(area.position, area.end)
	if player.global_position != nearest:
		var next := _room_past_edge(player.global_position, (player.global_position - nearest).sign())
		var arrival := _arrival_in(next, player.global_position) if next else Vector2.INF
		if arrival != Vector2.INF:
			_scroll_to(next, arrival)
			return
		player.global_position = nearest
	if player.is_grounded: # So bouncing doesn't shake the view
		_seen_elevation = move_toward(_seen_elevation, player.elevation, climb_speed * delta)
	camera.global_position = _camera_position(current_room, player.global_position)


# In place of the rooms it has. The player starts at `start`
func use_rooms(blueprints: Array[RoomBlueprint], start: Vector2):
	for child in get_children():
		if child is not Room: continue
		remove_child(child)
		child.queue_free()
	_waiting.clear()
	_tied.clear()
	_saved.clear()
	for blueprint in blueprints: _waiting[StringName(blueprint.name)] = blueprint
	for blueprint in blueprints:
		for other in blueprint.tied_rooms():
			_tied.get_or_add(StringName(blueprint.name), []).append(other)
			_tied.get_or_add(other, []).append(StringName(blueprint.name))
	_seen.clear()
	current_room = room_at(start)
	assert(current_room != null, "the player starts outside every room")
	_put_player(Vector3(start.x, start.y, 0.0))
	_entry = _place_of_player()
	home = _entry
	_area_entry = _entry
	_land_entry = _entry


# Makes it if it still waits. Null when there is none
func room_named(room_name: StringName) -> Room:
	if _waiting.has(room_name): _make(room_name)
	return get_node_or_null(NodePath(room_name)) as Room


# What lies at a path below the world, in a room that may still have to be made
func find(path: NodePath) -> Node:
	if path.is_empty() or not room_named(path.get_name(0)): return null
	return get_node_or_null(path)


# Whether it lies in a room that isn't made yet
func is_waiting(path: NodePath) -> bool:
	return not path.is_empty() and _waiting.has(path.get_name(0))


# Every room, as a `Room` or as the `RoomBlueprint` of one that waits
func all_rooms() -> Array[Object]:
	var found: Array[Object] = []
	for child in get_children(): if child is Room: found.append(child)
	found.append_array(_waiting.values())
	return found


# With all it is tied to, so triggers are heard in rooms she hasn't been to
func _make(room_name: StringName):
	var names: Array[StringName] = [room_name]
	for at_name in names: # Grows meanwhile
		for other: StringName in _tied.get(at_name, []): if other not in names and _waiting.has(other): names.append(other)
	var rooms: Array[BuiltRoom] = []
	for at_name in names:
		var room := _waiting[at_name].to_room()
		_waiting.erase(at_name)
		add_child(room)
		room.set_running(false)
		room.hide()
		_connect(room)
		rooms.append(room)
	for room in rooms: room.link_to(self)
	for room in rooms:
		room.load_data(_saved.get(room.name, {}))
		_saved.erase(room.name)
	if _was_loaded: for room in rooms: room.settle_bodies()
	for room in rooms: room_made.emit(room)


# Places are x, y and height
func to_data() -> Dictionary:
	var rooms := {}
	for child in get_children(): if child is Room: rooms[child.name] = child.to_data()
	rooms.merge(_saved)
	var safe := player.safe_place()
	return {"rooms": rooms, "place": _to_list(safe if safe != Vector3.INF else _entry), "entry": _to_list(_entry), "area_entry": _to_list(_area_entry), "land_entry": _to_list(_land_entry), "seen": _seen.keys()}


func load_data(data: Dictionary):
	var rooms: Dictionary = data.get("rooms", {})
	for room_name in rooms:
		if _waiting.has(StringName(room_name)): _saved[StringName(room_name)] = rooms[room_name]
		elif has_node(NodePath(room_name)): (get_node(NodePath(room_name)) as Room).load_data(rooms[room_name])
	for room in get_children(): if room is Room: room.settle_bodies()
	_was_loaded = true
	for room_name in _saved.keys(): if Room.has_open_quest(_saved.get(room_name, {})): room_named(room_name) # It hears of all that is done
	for room_name: String in data.get("seen", []): _seen[StringName(room_name)] = true
	var place := _from_list(data.get("place", []))
	if not _put_player(place): return
	var entry := _from_list(data.get("entry", []))
	_entry = entry if entry != Vector3.INF and room_at(Vector2(entry.x, entry.y)) == current_room else place
	var area_entry := _from_list(data.get("area_entry", []))
	_area_entry = area_entry if area_entry != Vector3.INF and room_at(Vector2(area_entry.x, area_entry.y)) else _entry
	var land_entry := _from_list(data.get("land_entry", []))
	_land_entry = land_entry if land_entry != Vector3.INF and room_at(Vector2(land_entry.x, land_entry.y)) else _entry


# A `Room` or a `RoomBlueprint`
func has_seen(room: Object) -> bool:
	return _seen.has(StringName(room.name))


func _set_current_room(room: Room):
	current_room = room
	if room: _seen[room.name] = true


# To where she came into the area, for when she is stuck
func return_to_entrance():
	_return_to(_area_entry)


# Not as far as the area's entrance outside, where that is large
func _return_to(place: Vector3):
	if is_scrolling: return
	leaving_room.emit()
	_tidy(current_room)
	_let_bosses_sleep(current_room)
	_put_player(place)
	_entry = place


# At once, without scrolling. False where there is no room
func _put_player(place: Vector3) -> bool:
	var room := room_at(Vector2(place.x, place.y)) if place != Vector3.INF else null
	if not room: return false
	current_room.set_running(false)
	current_room.hide()
	current_room = room
	room.appear()
	room.set_running(true)
	room.admit(player)
	player.teleport(Vector2(place.x, place.y), place.z)
	player.forget_past()
	_seen_elevation = place.z
	camera.global_position = _camera_position(room, player.global_position)
	camera.reset_physics_interpolation()
	return true


func _place_of_player() -> Vector3:
	return Vector3(player.global_position.x, player.global_position.y, player.elevation)


func _to_list(place: Vector3) -> Array:
	return [place.x, place.y, place.z]


func _from_list(list: Array) -> Vector3:
	return Vector3(list[0], list[1], list[2]) if list.size() == 3 else Vector3.INF


# Null where there is no room
func room_at(point: Vector2) -> Room:
	for child in get_children():
		if child is Room and child.bounds().has_point(point): return child
	for blueprint: RoomBlueprint in _waiting.values(): if blueprint.bounds().has_point(point): return room_named(blueprint.name)
	return null


# Null where there is no way on
func _room_past_edge(point: Vector2, side: Vector2) -> Room:
	var beyond := point + side * exit_margin
	var room := room_at(beyond)
	if not room or room == current_room or room.ground_at(room.cell_at(beyond)) == Space.Ground.WALL: return null
	return room


# The nearest place inside that has room for all of her, not in water or a pit if that can be helped. INF where there is
# none, up to a tile away
func _arrival_in(room: Room, point: Vector2) -> Vector2:
	var inside := room.bounds().grow(-entry_margin)
	var first := point.clamp(inside.position, inside.end)
	var allowed := room.bounds().grow(-exit_margin - 1.0) # Closer to the edge where a shut gate stands right behind it
	var best := Vector2.INF
	var wet := Vector2.INF
	for y in range(-ARRIVAL_REACH, ARRIVAL_REACH + 1, ARRIVAL_STEP):
		for x in range(-ARRIVAL_REACH, ARRIVAL_REACH + 1, ARRIVAL_STEP):
			var place := first + Vector2(x, y)
			if not allowed.has_point(place) or room.is_blocked(player, Rect2(place - player.footprint / 2.0, player.footprint), player.elevation): continue
			if room.ground_at(room.cell_at(place)) in [Space.Ground.WATER, Space.Ground.PIT]:
				if place.distance_to(first) < wet.distance_to(first): wet = place
			elif place.distance_to(first) < best.distance_to(first): best = place
	return best if best != Vector2.INF and not (player.is_swimming() and wet != Vector2.INF) else wet


# Player and rooms stand still meanwhile
func _scroll_to(room: Room, arrival: Vector2):
	is_scrolling = true
	leaving_room.emit()
	current_room.set_running(false)
	room.appear()
	player.process_mode = PROCESS_MODE_DISABLED
	var tween := create_tween().set_parallel().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(camera, ^"global_position", _camera_position(room, arrival), scroll_time)
	tween.tween_property(player, ^"global_position", arrival, scroll_time)
	await tween.finished
	current_room.hide() # High ground would stick out into the rooms above
	_tidy(current_room)
	var before := current_room
	current_room = room
	room.set_running(true)
	room.admit(player)
	_change_area(before)
	_let_bosses_sleep(before)
	_entry = _place_of_player()
	_remember_entries(before)
	player.forget_past()
	player.process_mode = PROCESS_MODE_INHERIT
	is_scrolling = false


func _remember_entries(before: Room):
	if before.area_name() != current_room.area_name(): _area_entry = _entry
	if before.land_name() != current_room.land_name(): _land_entry = _entry


# Enemies everywhere come back, so nobody farms or empties a room by walking in and out
func _change_area(before: Room):
	if current_room.area_name() == before.area_name(): return
	for child in get_children(): if child is Room: child.bring_back_living()
	area_entered.emit(current_room)


# They start the fight anew when she comes back
func _let_bosses_sleep(room: Room):
	for child in room.get_children(): if child is Boss: child.sleep()


# Also what comes later, such as enemies that are back
func _connect(room: Room):
	room.dropped.connect(_on_dropped.bind(room))
	room.way_back_wanted.connect(func(body: Body): if body == player: _return_to.call_deferred(_land_entry))
	for child in room.get_children(): _connect_body(child)
	room.child_entered_tree.connect(_connect_body)


func _connect_body(body: Node):
	if body is Entrance and not body.entered.is_connected(_on_entered): body.entered.connect(_on_entered)
	if body.has_signal(&"sent_back") and not body.is_connected(&"sent_back", _return_to_entry): body.connect(&"sent_back", _return_to_entry)
	if body is Enemy and not body.fell.is_connected(_on_enemy_fell): body.fell.connect(_on_enemy_fell)
	if body is Boss and not body.woke.is_connected(_on_boss_woke): body.woke.connect(_on_boss_woke)
	if body is LostItem and not body.collected.is_connected(_on_item_found): body.collected.connect(_on_item_found.bind(body), CONNECT_ONE_SHOT)


# Where she came into the room. Later in the frame, as the warden asks while the room runs
func _return_to_entry():
	_put_player.call_deferred(_entry)


func _on_enemy_fell(enemy: Enemy):
	get_tree().call_group(QuestGiver.GROUP, &"note", "defeat", enemy.kind)
	if enemy is Boss: boss_fell.emit()


func _on_item_found(item: LostItem):
	found.emit("You found " + item.title)
	get_tree().call_group(QuestGiver.GROUP, &"note", "fetch", item.item)
	for blueprint: RoomBlueprint in _waiting.values(): if blueprint.has_quest(): _saved.get_or_add(StringName(blueprint.name), {}).get_or_add("found", []).append(item.item)


func _on_boss_woke(boss: Boss):
	boss_met.emit(boss)


func _on_entered(entrance: Entrance):
	if is_scrolling: return
	var other := find(NodePath(entrance.leads_to)) as Entrance
	if other:
		Sound.play(&"door")
		_go_through.call_deferred(other)
	else: push_error("%s leads nowhere: %s" % [entrance.name, entrance.leads_to])


# What puzzles need is back where it started
func _tidy(room: Room):
	room.bring_back_broken()
	room.send_back_visitors()
	room.put_back_moved()


# Deferred, because it is still in the middle of its tick
func _on_dropped(body: Body, cell: Vector2i, room: Room):
	var below := room_named(room.below)
	if not below:
		push_error("There is no room %s below %s" % [room.below, room.name])
		return
	if body is Player: _drop_player.call_deferred(below, cell + room.below_offset)
	else: below.take_in.call_deferred(body, cell + room.below_offset)


func _drop_player(below: Room, cell: Vector2i):
	if is_scrolling: return
	is_scrolling = true
	leaving_room.emit()
	current_room.set_running(false)
	player.process_mode = PROCESS_MODE_DISABLED
	await _fade(Color.BLACK)
	_tidy(current_room)
	var before := current_room
	var place := below.center_of(cell)
	_put_player(Vector3(place.x, place.y, below.height_at(cell) + Room.DROP_HEIGHT))
	_seen_elevation = below.height_at(cell)
	_change_area(before)
	_let_bosses_sleep(before)
	_entry = Vector3(place.x, place.y, below.height_at(cell))
	player.process_mode = PROCESS_MODE_INHERIT
	await _fade(Color.WHITE)
	is_scrolling = false


# Fades out here and in at the other entrance
func _go_through(other: Entrance):
	is_scrolling = true
	leaving_room.emit()
	current_room.set_running(false)
	player.process_mode = PROCESS_MODE_DISABLED
	await _fade(Color.BLACK)
	_tidy(current_room)
	var before := current_room
	var place := other.way_out_place()
	_put_player(Vector3(place.x, place.y, other.elevation))
	_change_area(before)
	_let_bosses_sleep(before)
	player.facing = -other.way_in if other.way_in else Vector2.DOWN
	_entry = _place_of_player()
	_remember_entries(before)
	player.process_mode = PROCESS_MODE_INHERIT
	await _fade(Color.WHITE)
	is_scrolling = false


func _fade(color: Color):
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(self, ^"modulate", color, FADE_SECONDS)
	await tween.finished


# Centered on `focus`, as high up as the player is, where the room is larger than the view, else on the room. Not in whole
# pixels, or it would move unevenly
func _camera_position(room: Room, focus: Vector2) -> Vector2:
	var area := room.bounds()
	var most := area.end - view_size
	var place := (focus - Vector2(0, _seen_elevation) - view_size / 2).clamp(area.position, most.max(area.position))
	if most.x < area.position.x: place.x = (area.position.x + most.x) / 2.0
	if most.y < area.position.y: place.y = (area.position.y + most.y) / 2.0
	return place
