class_name MenuList extends Control

# Lines of text with a cursor, for every menu that isn't a grid. It only reports what was picked.
# Works with the keys for walking, a controller and the mouse, also while the game is paused

signal chosen(index: int)
signal turned(index: int, way: int) # Left (-1) or right (1), for lines that hold a value
signal cancelled

const ROW = 20.0 # Pixels
const FONT_SIZE = 16
const INDENT = 16.0 # Pixels left of the text, for the cursor
const GOLD = Color(0.957, 0.769, 0.298)
const PLAIN = Color(0.89, 0.91, 0.95)
const DIM = Color(0.5, 0.54, 0.66)
const ACCEPT: Array[StringName] = [&"ui_accept", &"grab", &"attack"]
const CANCEL: Array[StringName] = [&"ui_cancel", &"roll"]
const WAYS: Dictionary[StringName, Vector2i] = {&"move_up": Vector2i.UP, &"move_down": Vector2i.DOWN, &"move_left": Vector2i.LEFT, &"move_right": Vector2i.RIGHT}

@export var is_centered := false

var is_listening := false: set = _set_listening
var cursor := 0

var _lines: PackedStringArray
var _disabled: Array[int] = []


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	mouse_filter = MOUSE_FILTER_IGNORE


func _input(event: InputEvent) -> void:
	if not is_listening or not is_visible_in_tree() or get_viewport().gui_get_focus_owner() is LineEdit: return
	if event is InputEventMouse:
		_on_mouse(event)
		return
	if event.is_echo() or not event.is_pressed(): return
	for action in WAYS: if event.is_action_pressed(action): _go(WAYS[action])
	var is_accepted := ACCEPT.any(event.is_action)
	if not is_accepted and not CANCEL.any(event.is_action): return
	get_viewport().set_input_as_handled() # First, since the choice may end the whole scene
	if is_accepted: _choose()
	else:
		Sound.play(&"back")
		cancelled.emit()


func _draw() -> void:
	var font := get_theme_default_font()
	for i in _lines.size():
		var color := DIM if i in _disabled else GOLD if i == cursor and is_listening else PLAIN
		var width := font.get_string_size(_lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE).x
		var left := roundf((size.x - width) / 2.0) if is_centered else INDENT
		draw_string(font, Vector2(left, ROW * i + FONT_SIZE), _lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, FONT_SIZE, color)
		if i != cursor or not is_listening: continue
		var tip := Vector2(left - 6.0, ROW * i + ROW / 2.0 + 1.0)
		draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(-6, -5), tip + Vector2(-6, 5)]), GOLD)


# Disabled lines can be seen but not chosen
func show_lines(lines: PackedStringArray, start := 0, disabled: Array[int] = []):
	_lines = lines
	_disabled = disabled
	cursor = clampi(start, 0, maxi(0, lines.size() - 1))
	while cursor in disabled and cursor < lines.size() - 1: cursor += 1
	custom_minimum_size.y = ROW * lines.size()
	size.y = custom_minimum_size.y
	queue_redraw()


func _go(way: Vector2i):
	if not _lines: return
	if way.x: turned.emit(cursor, way.x)
	else: _point_at(posmod(cursor + way.y, _lines.size()))


func _choose():
	if not _lines: return
	Sound.play(&"refuse" if cursor in _disabled else &"choose")
	if cursor not in _disabled: chosen.emit(cursor)


func _on_mouse(event: InputEventMouse):
	var place := get_global_transform_with_canvas().affine_inverse() * event.position
	var row := floori(place.y / ROW)
	if place.x < 0.0 or place.x > size.x or row < 0 or row >= _lines.size(): return
	var click := event as InputEventMouseButton
	if event is InputEventMouseMotion and event.relative: _point_at(row)
	elif click and click.pressed and click.button_index == MOUSE_BUTTON_LEFT:
		_point_at(row)
		_choose()


func _point_at(row: int):
	if row == cursor: return
	cursor = row
	Sound.play(&"cursor")
	queue_redraw()


func _set_listening(value: bool):
	is_listening = value
	queue_redraw()
