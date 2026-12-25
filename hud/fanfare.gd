class_name Fanfare extends Control

# When she gets something new that matters, she holds it up among sparkles while the game stands still and the music makes
# way. What arrives from elsewhere only sparkles, so it never stops her in a fight

const SECONDS = 2.2 # Placeholder
const SPARKLE_SECONDS = 1.2
const LEAST_SECONDS = 0.6 # Before a button ends it
const FONT = preload("res://assets/fonts/title_outlined.fnt")
const SOUND = &"fanfare"
const ABOVE_HEAD = 58.0 # Pixels from her feet to the middle of the picture
const BELOW = 26.0 # Pixels from her feet to the words
const RISE_SECONDS = 0.25
const SPARKLES = 9
const RADIUS = 30.0
const COLORS: Array[Color] = [Color("fff6c8"), Color("f4c44c"), Color("9fe8f4")]

static var is_wanted := true # Tests play on without it

var _player: Player
var _picture: Texture2D
var _title := ""
var _age := 0.0
var _is_holding := false # The game stands still
var _is_ending := false


func _ready() -> void:
	process_mode = PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	hide()


func _input(event: InputEvent) -> void:
	if not _is_holding or event is InputEventMouseMotion or event is InputEventJoypadMotion: return
	get_viewport().set_input_as_handled()
	if _age >= LEAST_SECONDS and event.is_pressed() and not event.is_echo() and (MenuList.ACCEPT + MenuList.CANCEL).any(event.is_action): _end()


func _process(delta: float) -> void:
	if not visible: return
	if not is_instance_valid(_player):
		hide()
		return
	if _is_holding: get_tree().paused = true # Also when a dialog before it just ended
	_age += delta
	if _is_holding and _age >= SECONDS: _end()
	elif not _is_holding and _age >= SPARKLE_SECONDS: hide()
	queue_redraw()


func start(player: Player, picture: Texture2D, title: String, is_here: bool):
	if not is_wanted: return
	_player = player
	_picture = picture
	_title = title
	_age = 0.0
	_is_ending = false
	_is_holding = is_here
	Sound.play(SOUND)
	show()
	if not is_here: return
	Music.duck(SECONDS)
	player.hold_up()
	get_tree().paused = true


# A moment later, so the button that ended it does nothing else
func _end():
	if _is_ending: return
	_is_ending = true
	for i in 2: await get_tree().physics_frame
	if not _is_ending: return # Another began meanwhile
	_is_holding = false
	hide()
	get_tree().paused = false


func _draw() -> void:
	if not is_instance_valid(_player): return
	var feet := (_player.get_global_transform_with_canvas().origin - Vector2(0, _player.elevation)).round()
	var middle := feet - Vector2(0, ABOVE_HEAD)
	if _is_holding: middle.y += roundf((1.0 - minf(_age / RISE_SECONDS, 1.0)) * 20.0)
	else: middle = feet - Vector2(0, 20)
	_draw_sparkles(middle)
	if not _is_holding: return
	if _picture:
		var side := float(_picture.get_height())
		var frames := maxi(1, roundi(_picture.get_width() / side))
		draw_texture_rect_region(_picture, Rect2((middle - Vector2.ONE * side / 2.0).round(), Vector2.ONE * side), Rect2(side * (int(_age * 8.0) % frames), 0, side, side))
	draw_string(FONT, Vector2(0, feet.y + BELOW), _title, HORIZONTAL_ALIGNMENT_CENTER, size.x, MenuList.FONT_SIZE, MenuList.GOLD)


# Little stars that turn around it, each growing and going out in its own time
func _draw_sparkles(middle: Vector2):
	for i in SPARKLES:
		var life := fposmod(_age * 1.4 + i * 0.37, 1.0)
		var place := (middle + Vector2.from_angle(TAU * i / SPARKLES + _age * 0.9) * RADIUS * (0.6 + 0.5 * life)).round()
		var length := roundf(5.0 * sin(life * PI))
		var color := COLORS[i % COLORS.size()]
		draw_rect(Rect2(place - Vector2(length, 0), Vector2(length * 2.0 + 1.0, 1.0)), color)
		draw_rect(Rect2(place - Vector2(0, length), Vector2(1.0, length * 2.0 + 1.0)), color)
		if length > 2.0: draw_rect(Rect2(place - Vector2.ONE, Vector2.ONE * 3.0), color)
