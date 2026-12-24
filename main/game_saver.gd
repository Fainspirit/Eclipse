class_name GameSaver extends Node

# Saves the game by itself: every few seconds, when leaving a room and when closing. A run keeps
# its game in its own file, a normal game has one save. The player and the rooms say what is
# worth keeping

const SECONDS = 5.0

static var file := "user://saves/game.json" # Empty to save nothing but runs, for tests

@export var player: Player
@export var world: World

var _session: RunSession
var _run: WorldRun # Whose game this scene plays. Null for a normal one
var _seconds_left := SECONDS


# Loads what there is
func begin(session: RunSession):
	_session = session
	_run = session.run
	session.leaving_game.connect(save)
	world.leaving_room.connect(save)
	session.console.add_command("new_game", "new_game", "start the normal game over. The old save is kept as game.json.old", 0, 0, _start_over)
	var data := _run.game if _run else SaveFile.read(file)
	if not data: return
	player.load_data(data.get("player", {}))
	world.load_data(data.get("world", {}))


func _physics_process(delta: float) -> void:
	_seconds_left -= delta
	if _seconds_left > 0.0: return
	_seconds_left = SECONDS
	save()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST: save()


# Not while she is dying; main decides what comes after that
func save():
	if not player.is_dead(): _write(player.to_data(), world.to_data())


# She goes on from where she entered the room or from home, with all her health
func save_after_death(goes_home := false):
	var player_data := player.to_data()
	player_data.health.current = player_data.health.maximum
	player_data.erase("mana")
	var world_data := world.to_data()
	if goes_home: world_data.entry = [world.home.x, world.home.y, world.home.z]
	world_data.place = world_data.entry
	_write(player_data, world_data)


func _write(player_data: Dictionary, world_data: Dictionary):
	if not _session: return
	var data := {"player": player_data, "world": world_data}
	if _run:
		data.given = _run.given
		_run.game = data
		_run.save()
	elif file: SaveFile.write(file, data)


func _start_over(_words: PackedStringArray, _text: String):
	if _run:
		_session.console.write("This is a run. Use leave_run first")
		return
	set_physics_process(false)
	_session.leaving_game.disconnect(save)
	if FileAccess.file_exists(file): DirAccess.rename_absolute(file, file + ".old")
	_session.restart()
