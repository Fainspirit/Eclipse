class_name TitleScreen extends Control

# What the game starts with, over a main scene that stands still. Only reports what was picked

signal picked(choice: Choice)
signal run_picked(run: WorldRun) # One of the older ones

enum Choice { CONTINUE, OLDER_RUNS, OLD_KINGDOM, SHUFFLED_KINGDOM, RANDOM_WORLD, TEST_ROOMS, SETTINGS, QUIT }

const PICTURE = preload("res://assets/art/ui/title.png")
const LINES: Dictionary[Choice, String] = {Choice.CONTINUE: "Continue", Choice.OLDER_RUNS: "Older runs", Choice.OLD_KINGDOM: "The Old Kingdom", Choice.SHUFFLED_KINGDOM: "Shuffled Kingdom", Choice.RANDOM_WORLD: "Random world",
	Choice.TEST_ROOMS: "Test rooms", Choice.SETTINGS: "Settings", Choice.QUIT: "Quit"}
const LIST_TOP = 232.0
const LIST_WIDTH = 240.0
const RUNS_WIDTH = 400.0
const BOTTOM = 356.0 # Of a list that is too long to start at its place
const LINE_BACK = Color(0.04, 0.03, 0.1, 0.55)

static var is_wanted := true # Off while a game is played, and in tests

var _choices: Array[Choice] = []
var _list := MenuList.new()
var _settings := SettingsList.new()
var _runs := RunList.new()


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	set_anchors_preset(PRESET_FULL_RECT)
	hide()
	for list: MenuList in [_list, _settings, _runs]:
		list.is_centered = true
		list.size.x = RUNS_WIDTH if list == _runs else LIST_WIDTH
		list.position = Vector2(size.x / 2 - list.size.x / 2, LIST_TOP)
		add_child(list)
	_settings.hide()
	_runs.hide()
	_list.chosen.connect(func(index: int): _pick(_choices[index]))
	_settings.cancelled.connect(_go_back)
	_runs.cancelled.connect(_go_back)
	_runs.run_picked.connect(run_picked.emit)


func open(can_continue: bool, has_older_runs: bool):
	_choices.assign(LINES.keys().filter(func(choice: Choice) -> bool:
		return (choice != Choice.CONTINUE or can_continue) and (choice != Choice.OLDER_RUNS or has_older_runs)))
	if not OS.is_debug_build(): _choices.erase(Choice.TEST_ROOMS)
	var lines: PackedStringArray
	for choice in _choices: lines.append(LINES[choice])
	_list.show_lines(lines)
	_list.position.y = minf(LIST_TOP, BOTTOM - _list.size.y)
	_list.is_listening = true
	show()


func _draw() -> void:
	draw_texture(PICTURE, Vector2.ZERO)
	var list: MenuList = _runs if _runs.visible else _list
	draw_rect(Rect2(list.position - Vector2(0, 4), Vector2(list.size.x, maxf(126, list.size.y + 6))), LINE_BACK)


func _pick(choice: Choice):
	if choice not in [Choice.SETTINGS, Choice.OLDER_RUNS]:
		picked.emit(choice)
		return
	_list.is_listening = false
	_list.hide()
	if choice == Choice.SETTINGS: _settings.open()
	else: _runs.open()
	queue_redraw()


func _go_back():
	for list: MenuList in [_settings, _runs]:
		list.is_listening = false
		list.hide()
	queue_redraw()
	_list.show()
	_list.is_listening = true
