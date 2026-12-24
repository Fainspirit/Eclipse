class_name TitleScreen extends Control

# What the game starts with, over a main scene that stands still. Only reports what was picked

signal picked(choice: Choice)

enum Choice { CONTINUE, OLD_KINGDOM, RANDOM_WORLD, TEST_ROOMS, SETTINGS, QUIT }

const PICTURE = preload("res://assets/art/ui/title.png")
const LINES: Dictionary[Choice, String] = {Choice.CONTINUE: "Continue", Choice.OLD_KINGDOM: "The Old Kingdom", Choice.RANDOM_WORLD: "Random world",
	Choice.TEST_ROOMS: "Test rooms", Choice.SETTINGS: "Settings", Choice.QUIT: "Quit"}
const LIST_TOP = 232.0
const LIST_WIDTH = 240.0
const LINE_BACK = Color(0.04, 0.03, 0.1, 0.55)

static var is_wanted := true # Off while a game is played, and in tests

var _choices: Array[Choice] = []
var _list := MenuList.new()
var _settings := SettingsList.new()


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	set_anchors_preset(PRESET_FULL_RECT)
	hide()
	for list: MenuList in [_list, _settings]:
		list.is_centered = true
		list.position = Vector2(size.x / 2 - LIST_WIDTH / 2, LIST_TOP)
		list.size.x = LIST_WIDTH
		add_child(list)
	_settings.hide()
	_list.chosen.connect(func(index: int): _pick(_choices[index]))
	_settings.cancelled.connect(_close_settings)


func open(can_continue: bool):
	_choices.assign(LINES.keys().filter(func(choice: Choice) -> bool:
		return choice != Choice.CONTINUE or can_continue))
	if not OS.is_debug_build(): _choices.erase(Choice.TEST_ROOMS)
	var lines: PackedStringArray
	for choice in _choices: lines.append(LINES[choice])
	_list.show_lines(lines)
	_list.is_listening = true
	show()


func _draw() -> void:
	draw_texture(PICTURE, Vector2.ZERO)
	draw_rect(Rect2(_list.position - Vector2(0, 4), Vector2(LIST_WIDTH, 126)), LINE_BACK)


func _pick(choice: Choice):
	if choice != Choice.SETTINGS:
		picked.emit(choice)
		return
	_list.is_listening = false
	_list.hide()
	_settings.open()


func _close_settings():
	_settings.is_listening = false
	_settings.hide()
	_list.show()
	_list.is_listening = true
