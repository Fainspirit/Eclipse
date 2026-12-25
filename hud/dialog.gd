class_name Dialog extends Control

# A box with someone's words and maybe answers to pick from. Their name stands above it. It always has room for
# three lines, which no text may need more than. The game stands still meanwhile. Whoever asks
# waits for the answer: `var answer := await dialog.ask(...)`

const TITLE_FONT = preload("res://assets/fonts/title_outlined.fnt")
const BOX = preload("res://assets/art/ui/box.png")
const CORNER = 8 # Pixels of the box that keep their size
const PLACE = Rect2(24, 0, 432, 352) # Of the screen. The box stands on its bottom
const LINES = 3
const PADDING = 8.0 # Pixels above and below the words
const MARGIN = 14.0
const FONT_SIZE = 16
const LETTERS_PER_SECOND = 70.0 # Placeholder
const LETTERS_PER_SOUND = 6.0 # Placeholder
const NO_ANSWER = -1

var is_open := false

var _box := StyleBoxTexture.new()
var _speaker := Label.new()
var _words := Label.new()
var _answers := MenuList.new()
var _letters := 0.0
var _options: PackedStringArray

signal _answered(answer: int)


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()
	_box.texture = BOX
	_box.set_texture_margin_all(CORNER)
	for label: Label in [_speaker, _words]:
		label.add_theme_font_size_override(&"font_size", FONT_SIZE)
		label.add_theme_constant_override(&"line_spacing", 0)
		add_child(label)
	_speaker.add_theme_font_override(&"font", TITLE_FONT)
	_speaker.add_theme_color_override(&"font_color", MenuList.GOLD)
	_words.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_words.size.x = PLACE.size.x - 2.0 * MARGIN
	add_child(_answers)
	_answers.chosen.connect(_finish)
	_answers.cancelled.connect(func(): _finish(NO_ANSWER))


# Returns the number of the option, or NO_ANSWER when it was called off or there are none
func ask(speaker: String, words: String, options: PackedStringArray = [], disabled: Array[int] = []) -> int:
	if is_open: return NO_ANSWER
	var was_paused := get_tree().paused
	is_open = true
	get_tree().paused = true
	_options = options
	_speaker.text = speaker
	_words.text = words
	_letters = 0.0
	_words.visible_characters = 0
	_answers.show_lines(options, 0, disabled)
	_answers.is_listening = false
	_answers.hide()
	_lay_out()
	show()
	var answer: int = await _answered
	hide()
	_answers.is_listening = false
	for i in 2: await get_tree().physics_frame # So the button that closed it does nothing else
	is_open = false
	get_tree().paused = was_paused
	return answer


# Several boxes, one after the other
func say(speaker: String, pages: PackedStringArray):
	for page in pages: await ask(speaker, page)


# How many lines a text takes here, for tests
func lines_of(text: String) -> int:
	_words.text = text
	return _words.get_line_count()


func _process(delta: float) -> void:
	if not visible or _is_said(): return
	var before := int(_letters / LETTERS_PER_SOUND)
	_letters += LETTERS_PER_SECOND * delta
	if _speaker.text and int(_letters / LETTERS_PER_SOUND) > before: Sound.play(&"talk")
	_words.visible_characters = int(_letters)
	if _is_said(): _on_said()


func _input(event: InputEvent) -> void:
	if not visible or _answers.is_listening or event.is_echo() or not event.is_pressed(): return
	if get_viewport().gui_get_focus_owner() is LineEdit: return
	var click := event as InputEventMouseButton
	if not (click and click.button_index == MOUSE_BUTTON_LEFT or not click and (MenuList.ACCEPT + MenuList.CANCEL).any(event.is_action)): return
	get_viewport().set_input_as_handled()
	if not _is_said(): _on_said()
	elif not _options: _finish(NO_ANSWER)


func _draw() -> void:
	draw_style_box(_box, _frame())
	if _is_said() and not _options: # More to come, or the end
		var tip := _frame().end - Vector2(18, 10)
		draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(-5, -6), tip + Vector2(5, -6)]), MenuList.GOLD)


func _is_said() -> bool:
	return _words.visible_characters < 0 or _words.visible_characters >= _words.text.length()


func _on_said():
	_words.visible_characters = -1
	_answers.visible = not _options.is_empty()
	_answers.is_listening = _answers.visible
	queue_redraw()


func _finish(answer: int):
	if visible: _answered.emit(answer)


func _frame() -> Rect2:
	var top := _words.position.y - PADDING
	return Rect2(PLACE.position.x, top, PLACE.size.x, PLACE.end.y - top)


func _lay_out():
	var line := float(_words.get_line_height())
	_words.size.y = line * maxi(LINES, _words.get_line_count()) # More only for names from other games
	var bottom := PLACE.end.y - PADDING
	if _options:
		_answers.position = Vector2(PLACE.position.x + MARGIN, bottom - MenuList.ROW * _options.size())
		_answers.size.x = PLACE.size.x - 2.0 * MARGIN
		bottom = _answers.position.y - 4.0
	_words.position = Vector2(PLACE.position.x + MARGIN, bottom - _words.size.y)
	_speaker.position = Vector2(PLACE.position.x + MARGIN, _words.position.y - PADDING - line - 2.0)
	queue_redraw()
