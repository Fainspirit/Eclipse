class_name PauseMenu extends Control

# Stops the game: quests, settings and ways out. Reports what goes beyond itself

signal title_wanted
signal quit_wanted
signal entrance_wanted # Of the area she is in

const TITLE_FONT = preload("res://assets/fonts/title.fnt")
const BOX = preload("res://assets/art/ui/box.png")
const PLACE = Rect2(60, 60, 360, 240)
const CORNER = 8
const MARGIN = 18.0
const SHADE = Color(0.04, 0.03, 0.1, 0.6)
const LINES = ["Go on", "Quests", "Settings", "Back to the entrance", "To the title screen", "Quit"]
const NO_QUESTS = "Nobody is waiting for anything. People with an exclamation mark above them have a quest."

var journal: Journal
var goal := "" # Of a run, shown above its quests

var _box := StyleBoxTexture.new()
var _title := Label.new()
var _text := Label.new()
var _list := MenuList.new()
var _settings := SettingsList.new()


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()
	_box.texture = BOX
	_box.set_texture_margin_all(CORNER)
	var inside := PLACE.grow(-MARGIN)
	for label: Label in [_title, _text]:
		label.add_theme_font_size_override(&"font_size", MenuList.FONT_SIZE)
		label.position = inside.position
		label.size.x = inside.size.x
		add_child(label)
	_title.add_theme_font_override(&"font", TITLE_FONT)
	_title.add_theme_color_override(&"font_color", MenuList.GOLD)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_text.position.y += 34.0
	for list: MenuList in [_list, _settings]:
		list.is_centered = true
		list.position = inside.position + Vector2(0, 50)
		list.size.x = inside.size.x
		add_child(list)
	_list.chosen.connect(_on_chosen)
	_list.cancelled.connect(close)
	_settings.cancelled.connect(_show_list.bind(2))


func _input(event: InputEvent) -> void:
	if event.is_echo() or not event.is_pressed(): return
	if visible and _text.visible and (MenuList.ACCEPT + MenuList.CANCEL).any(event.is_action): _show_list(1)
	elif visible and event.is_action(&"pause"): close()
	elif not visible and event.is_action(&"pause") and not get_tree().paused: open()
	else: return
	get_viewport().set_input_as_handled()


func open():
	get_tree().paused = true
	_show_list(0)
	show()


# A moment later, so the button that closed it does nothing else
func close():
	hide()
	_list.is_listening = false
	_settings.is_listening = false
	for i in 2: await get_tree().physics_frame
	if not visible: get_tree().paused = false


func _draw() -> void:
	draw_rect(get_rect(), SHADE)
	draw_style_box(_box, PLACE)


func _show_list(at: int):
	_title.text = "Paused"
	_text.hide()
	_settings.hide()
	_settings.is_listening = false
	_list.show_lines(LINES, at)
	_list.show()
	_list.is_listening = true


func _on_chosen(index: int):
	_list.is_listening = false
	match index:
		0: close()
		1: _show_quests()
		2:
			_title.text = "Settings"
			_list.hide()
			_settings.open()
		3:
			close()
			entrance_wanted.emit()
		4: title_wanted.emit()
		5: quit_wanted.emit()


func _show_quests():
	var lines: PackedStringArray
	if goal: lines.append(goal + "\n")
	for giver: QuestGiver in get_tree().get_nodes_in_group(QuestGiver.GROUP):
		if giver.has_started and not giver.is_taken: lines.append(("- %s. Done!" if giver.is_complete() else "- %s") % giver.task())
	if journal: for task in StoryTeller.tasks(journal): lines.append("- " + task)
	if lines.size() == (1 if goal else 0): lines.append(NO_QUESTS)
	if journal and journal.hint: lines.append("\nLast hint: " + journal.hint)
	_title.text = "Quests"
	_text.text = "\n".join(lines)
	_list.hide()
	_text.show()
