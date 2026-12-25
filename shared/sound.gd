class_name Sound extends RefCounted

# Plays sounds by the name of their file in assets/sound, from anywhere

const FOLDER = "res://assets/sound"
const BUS = &"Sound"
const TOGETHER_MS = 40 # The same one isn't started twice within this
const PITCH = 0.06 # How far each time may be off, so repeating doesn't get dull
const EXACT: Array[StringName] = [&"reward", &"fanfare", &"quest", &"buy", &"cursor", &"choose", &"back", &"death", &"heart", &"scale"]

static var _last: Dictionary[StringName, int] = {} # When each was started, in milliseconds
static var _random := RandomNumberGenerator.new() # Its own, so tests with a seed don't change
static var _hushed_until := 0 # Physics frame


static func play(sound: StringName):
	if not sound or Engine.get_physics_frames() < _hushed_until: return
	var now := Time.get_ticks_msec()
	if now - _last.get(sound, -TOGETHER_MS) < TOGETHER_MS: return
	_last[sound] = now
	var player := AudioStreamPlayer.new()
	player.stream = load(FOLDER.path_join(sound + ".wav"))
	player.bus = BUS
	player.process_mode = Node.PROCESS_MODE_ALWAYS
	if sound not in EXACT: player.pitch_scale = _random.randf_range(1.0 - PITCH, 1.0 + PITCH)
	player.finished.connect(player.queue_free)
	(Engine.get_main_loop() as SceneTree).root.add_child(player)
	player.play()


# While a game is set up, for doors that were open and torches that were lit
static func hush(ticks := 10):
	_hushed_until = Engine.get_physics_frames() + ticks
