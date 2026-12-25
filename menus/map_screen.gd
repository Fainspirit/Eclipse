class_name MapScreen extends Control

# Stops the game and shows the rooms she has been to, as they are now, with the doors in them and where she is.
# Outside, that is all the land around, with its names; inside, the building or dungeon. The keys for walking move a map that doesn't fit

const TITLE_FONT = preload("res://assets/fonts/title_outlined.fnt")
const NAME_FONT = preload("res://assets/fonts/text_outlined.fnt")
const NAME_LINE = 12.0 # Pixels from one line to the next
const NAME_BASE = 4.0 # Pixels from the middle of a line to its foot
const VIEW = Rect2(16, 32, 448, 320)
const TITLE_PLACE = Vector2(0, 22)
const SHADE = Color(0.04, 0.03, 0.1, 0.92)
const OUTLINE = Color(0.1, 0.07, 0.17)
const DOOR_COLOR = MenuList.GOLD
const PLAYER_COLOR = Color(0.95, 0.25, 0.3)
const LEAST_SCALE = 2 # Pixels per cell
const MOST_SCALE = 6
const MARGIN = 2 # Cells around the rooms
const PAN_SPEED = 240.0 # Pixels per second, placeholder
const BLINK_SECONDS = 0.4

var world: World

var _pictures: Dictionary[Object, ImageTexture] = {} # By `Room`, or `RoomBlueprint` where it isn't made yet
var _area := Rect2i() # Of all shown rooms, in cells of the world
var _cell_size := LEAST_SCALE
var _corner := Vector2.ZERO # Pixels of the map at the top left of the view
var _seconds := 0.0


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	clip_contents = true
	hide()


func _input(event: InputEvent) -> void:
	if event.is_echo() or not event.is_pressed(): return
	if visible and ([&"map", &"pause"] + MenuList.CANCEL).any(event.is_action): close()
	elif not visible and event.is_action(&"map") and not get_tree().paused and world: open()
	else: return
	get_viewport().set_input_as_handled()


func _process(delta: float) -> void:
	if not visible: return
	_seconds += delta
	_corner += Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down") * PAN_SPEED * delta
	_keep_in_view()
	queue_redraw()


func open():
	get_tree().paused = true
	_pictures.clear()
	_area = Rect2i()
	for room in shown_rooms():
		_pictures[room] = ImageTexture.create_from_image(_sketch(room))
		_area = _cells_of(room) if _pictures.size() == 1 else _area.merge(_cells_of(room))
	_area = _area.grow(MARGIN)
	_cell_size = clampi(int(minf(VIEW.size.x / _area.size.x, VIEW.size.y / _area.size.y)), LEAST_SCALE, MOST_SCALE)
	_corner = _on_map(world.player.global_position) - VIEW.size / 2.0
	_keep_in_view()
	_seconds = 0.0
	show()


# A moment later, so the button that closed it does nothing else
func close():
	hide()
	for i in 2: await get_tree().physics_frame
	if not visible: get_tree().paused = false


# Seen ones that lie side by side with hers, also over others, and those that say they are on the same map
func shown_rooms() -> Array[Object]:
	var here := world.current_room
	var found: Array[Object] = [here]
	var others := world.all_rooms()
	others.erase(here)
	var at := 0
	while at < found.size():
		var area := _cells_of(found[at])
		for other: Object in others.duplicate():
			var is_beside := area.grow(1).intersects(_cells_of(other))
			if not is_beside and (not here.map_name or other.map_name != here.map_name): continue
			found.append(other)
			others.erase(other)
		at += 1
	return found.filter(world.has_seen)


func _draw() -> void:
	draw_rect(get_rect(), SHADE)
	for room in _pictures:
		var place := _place_of(room)
		draw_rect(place.grow(1), OUTLINE)
		draw_texture_rect(_pictures[room], place, false)
		for door in _doors_of(room): _draw_mark(door, 1.0, DOOR_COLOR)
	for room in _pictures: _draw_name(room)
	if fmod(_seconds, BLINK_SECONDS * 2.0) < BLINK_SECONDS: _draw_mark(world.player.global_position, 3.0, PLAYER_COLOR)
	# What reaches out of the view
	draw_rect(Rect2(0, 0, size.x, VIEW.position.y - 4.0), OUTLINE)
	draw_string(TITLE_FONT, TITLE_PLACE, title(), HORIZONTAL_ALIGNMENT_CENTER, size.x, MenuList.FONT_SIZE, MenuList.GOLD)


func title() -> String:
	var room := world.current_room
	return room.map_name if room.map_name else String(room.name).trim_prefix("Placeholder").capitalize()


# What is written over a room: only the lands outside have names, and one alone has its own as the title
func name_of(room: Object) -> String:
	return "" if room.map_name or _pictures.size() < 2 else String(room.land).capitalize()


# One word per line, as many lands are narrow
func _draw_name(room: Object):
	var words := name_of(room).split(" ", false)
	var place := _place_of(room)
	for i in words.size():
		var foot := place.get_center().y + (i - (words.size() - 1) / 2.0) * NAME_LINE + NAME_BASE
		var width := NAME_FONT.get_string_size(words[i], HORIZONTAL_ALIGNMENT_LEFT, -1, MenuList.FONT_SIZE).x
		draw_string(NAME_FONT, Vector2(place.get_center().x - width / 2.0, foot).round(), words[i], HORIZONTAL_ALIGNMENT_LEFT, -1, MenuList.FONT_SIZE)


func _draw_mark(place: Vector2, radius: float, color: Color):
	var middle := (_on_map(place) - _corner + VIEW.position).round()
	draw_rect(Rect2(middle - Vector2.ONE * (radius + 1.0), Vector2.ONE * (radius + 1.0) * 2.0), OUTLINE)
	draw_rect(Rect2(middle - Vector2.ONE * radius, Vector2.ONE * radius * 2.0), color)


# One that isn't made yet has its first ground
func _sketch(room: Object) -> Image:
	if room is Room: return RoomSketch.of(room)
	var empty: BuiltRoom = room.to_empty_room()
	empty._read_layers()
	var image := RoomSketch.of(empty)
	empty.free()
	return image


func _doors_of(room: Object) -> PackedVector2Array:
	if room is RoomBlueprint: return room.doors()
	var doors: PackedVector2Array = []
	for body: Body in room.bodies: if body is Entrance and body.visible: doors.append(body.global_position)
	return doors


func _place_of(room: Object) -> Rect2:
	return Rect2((_on_map(room.bounds().position) - _corner + VIEW.position).round(), room.bounds().size / Space.TILE * _cell_size)


func _on_map(place: Vector2) -> Vector2:
	return (place / Space.TILE - Vector2(_area.position)) * _cell_size


func _cells_of(room: Object) -> Rect2i:
	return Rect2i(Vector2i((room.bounds().position / Space.TILE).round()), Vector2i(room.bounds().size) / Space.TILE)


# A map that fits is in the middle
func _keep_in_view():
	var spare := Vector2(_area.size * _cell_size) - VIEW.size
	for axis in 2: _corner[axis] = clampf(_corner[axis], 0.0, spare[axis]) if spare[axis] > 0.0 else spare[axis] / 2.0
