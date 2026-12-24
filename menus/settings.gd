class_name Settings extends RefCounted

# What the player chose for every game, kept apart from saves

const HIGHEST = 10 # Volume

static var file := "user://settings.json" # Empty to neither load nor save, for tests
static var music := 7
static var sound := 8
static var is_full_screen := false


static func load_and_apply():
	var data := SaveFile.read(file) if file else {}
	music = clampi(data.get("music", music), 0, HIGHEST)
	sound = clampi(data.get("sound", sound), 0, HIGHEST)
	is_full_screen = data.get("is_full_screen", is_full_screen)
	apply()


static func save():
	apply()
	if file: SaveFile.write(file, {"music": music, "sound": sound, "is_full_screen": is_full_screen})


static func apply():
	_set_volume(&"Music", music)
	_set_volume(&"Sound", sound)
	if DisplayServer.get_name() == "headless": return
	var is_full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	if is_full != is_full_screen: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if is_full_screen else DisplayServer.WINDOW_MODE_WINDOWED)


static func _set_volume(bus: StringName, volume: int):
	var index := AudioServer.get_bus_index(bus)
	if index < 0: return
	AudioServer.set_bus_mute(index, volume == 0)
	AudioServer.set_bus_volume_linear(index, pow(float(volume) / HIGHEST, 2.0)) # Even steps, to the ear
