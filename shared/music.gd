class_name Music extends AudioStreamPlayer

# One piece of music at a time, by the name of its file in assets/music. Goes on when the scene starts over,
# and fades from one to the next

const FOLDER = "res://assets/music"
const BUS = &"Music"
const FADE_SECONDS = 0.8
const SILENT = -50.0 # Decibels

static var current := "" # What plays now, or soon

static var _player: Music


# Nothing changes when it plays already. Empty for silence
static func play_piece(piece: String):
	if piece == current: return
	current = piece
	if is_instance_valid(_player): _player._leave()
	if not piece: return
	_player = Music.new()
	_player.stream = load(FOLDER.path_join(piece + ".ogg"))
	_player.stream.loop = true
	_player.bus = BUS
	_player.process_mode = PROCESS_MODE_ALWAYS
	_player.autoplay = true
	(Engine.get_main_loop() as SceneTree).root.add_child.call_deferred(_player)


func _leave():
	if not is_inside_tree():
		queue_free()
		return
	var tween := create_tween()
	tween.tween_property(self, ^"volume_db", SILENT, FADE_SECONDS)
	tween.tween_callback(queue_free)
