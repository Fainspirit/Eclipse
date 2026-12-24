class_name Console extends CanvasLayer

# A text box over the game for typing commands, opened with the key left of 1. Features add their own

signal toggled(is_open: bool)

const KEY = KEY_QUOTELEFT
const MOST_LINES = 200
const BACKGROUND = Color(0.05, 0.04, 0.08, 0.92)
const FONT_SIZE = 16

var _commands: Dictionary[String, Command] = {}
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


# The action gets the words after the name, and all of that text
func add_command(command_name: String, usage: String, description: String, least_words: int, most_words: int, action: Callable):
	_commands[command_name] = Command.new(usage, description, least_words, most_words, action)


func execute(line: String):
	var words := split(line)
	if not words: return
	var command_name := words[0].to_lower()
	var arguments := words.slice(1)
	if command_name == "help":
		for command: Command in _commands.values(): write("%s: %s" % [command.usage, command.description])
		write("The key left of 1 closes this. Quote names with spaces")
		return
	var command: Command = _commands.get(command_name)
	if not command: write("Unknown command. Enter help for all of them")
	elif arguments.size() < command.least_words or arguments.size() > command.most_words: write("Use it like this: " + command.usage)
	else: command.action.call(arguments, line.strip_edges().substr(command_name.length()).strip_edges())


# At spaces, except in quotes
func split(line: String) -> PackedStringArray:
	var words: PackedStringArray
	for found in RegEx.create_from_string("\"([^\"]*)\"|(\\S+)").search_all(line): words.append(found.get_string(1) + found.get_string(2))
	return words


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
	execute(line)


func _recall(step: int):
	_history_index = clampi(_history_index + step, 0, _history.size())
	_line.text = _history[_history_index] if _history_index < _history.size() else ""
	_line.caret_column = _line.text.length()


class Command:
	var usage: String
	var description: String
	var least_words: int
	var most_words: int
	var action: Callable


	func _init(command_usage: String, command_description: String, least: int, most: int, command_action: Callable) -> void:
		usage = command_usage
		description = command_description
		least_words = least
		most_words = most
		action = command_action
