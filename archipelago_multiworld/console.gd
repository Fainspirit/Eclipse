class_name MultiworldConsole extends CanvasLayer

# A text box over the game, opened with the key left of 1. It only reports what was entered

signal entered(line: String)
signal toggled(is_open: bool)

const KEY = KEY_QUOTELEFT
const MOST_LINES = 200
const BACKGROUND = Color(0.05, 0.04, 0.08, 0.92)
const FONT_SIZE = 10

var _line := LineEdit.new()
var _log := RichTextLabel.new()
var _history: PackedStringArray
var _history_index := 0


func _ready() -> void:
	layer = 10
	process_mode = PROCESS_MODE_ALWAYS
	hide()
	var background := ColorRect.new()
	background.color = BACKGROUND
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.add_child(box)
	_log.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_log.scroll_following = true
	_log.focus_mode = Control.FOCUS_NONE
	_log.add_theme_font_size_override("normal_font_size", FONT_SIZE)
	box.add_child(_log)
	_line.placeholder_text = "help"
	_line.keep_editing_on_text_submit = true
	_line.add_theme_font_size_override("font_size", FONT_SIZE)
	_line.text_submitted.connect(_on_submitted)
	box.add_child(_line)


func _input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if not key or not key.pressed: return
	if key.physical_keycode == KEY or visible and key.keycode == KEY_ESCAPE: toggle()
	elif visible and key.keycode == KEY_UP: _recall(-1)
	elif visible and key.keycode == KEY_DOWN: _recall(1)
	else: return
	get_viewport().set_input_as_handled()


func write(text: String):
	_log.add_text(text + "\n")
	while _log.get_paragraph_count() > MOST_LINES: _log.remove_paragraph(0)


func toggle():
	visible = not visible
	toggled.emit(visible)
	if visible: _line.grab_focus()
	else: _line.release_focus()


func _on_submitted(line: String):
	_line.clear()
	if not line.strip_edges(): return
	_history.append(line)
	_history_index = _history.size()
	write("> " + line)
	entered.emit(line)


func _recall(step: int):
	_history_index = clampi(_history_index + step, 0, _history.size())
	_line.text = _history[_history_index] if _history_index < _history.size() else ""
	_line.caret_column = _line.text.length()
