class_name StoryTeller extends Talker

# Someone in a story, who says something else as it goes on. Stories come from data/stories/, one file each.
# Every line has `if` (facts of the journal, "!" for unknown ones), `say` (pages), maybe `ask` (words, and options with `text`, and
# `say` and `learn` of their own, and `if` for ones only offered then), `learn` (facts), `hint_for` (as `Talker`, for
# what is said) and `gives` (the reward, once). The first line that fits is said.
# A part may also have `looks`: `if` and `look`, for one that changes

signal collected

const FOLDER = "res://people/data/stories"
const NEW = QuestGiver.NEW

static var _stories: Dictionary = {} # By name of the file

@export var story := ""
@export var part := "" # Who in it
@export var reward: Reward # Null when someone else decides what it gives, such as a run

var is_taken := false

var _data: Dictionary


static func all() -> Dictionary:
	if not _stories:
		for file in DirAccess.get_files_at(FOLDER):
			if file.get_extension() == "json": _stories[file.get_basename()] = JSON.parse_string(FileAccess.get_file_as_string(FOLDER.path_join(file)))
	return _stories


# What is left to do, one line for each story she is in
static func tasks(journal: Journal) -> PackedStringArray:
	var lines: PackedStringArray
	for story_name in all():
		for task: Dictionary in all()[story_name].get("tasks", []):
			if not journal.fits(task.get("if", [])): continue
			if task.text: lines.append(task.text)
			if not task.get("more", false): break # With `more`, later lines are told too, such as one clue each
	return lines


func _ready() -> void:
	_data = all()[story].people[part]
	speaker = _data.get("speaker", speaker)
	if _data.has("look"): look = _data.look
	if _data.has("thought"): thought = _data.thought


func _decide(_delta: float):
	if not _data.has("looks"): return
	for body in space.bodies:
		if body is not Player: continue
		for entry: Dictionary in _data.looks: if body.journal.fits(entry.if) and look != entry.look: look = entry.look


func to_data() -> Dictionary:
	return {"is_taken": true} if is_taken else {}


func load_data(data: Dictionary):
	is_taken = data.get("is_taken", false)


func clear_reward():
	reward = null


func mark_collected():
	is_taken = true


func be_used(user: Body, box: Control):
	var player := user as Player
	var dialog := box as Dialog
	for line: Dictionary in _data.lines:
		if not player.journal.fits(line.get("if", [])): continue
		var words := PackedStringArray(line.get("say", []))
		await dialog.say(speaker, player.journal.hear(line.hint_for, words) if line.has("hint_for") else words)
		if line.has("ask"):
			var texts: PackedStringArray
			var options: Array = line.ask.options.filter(func(option: Dictionary) -> bool: return player.journal.fits(option.get("if", [])))
			for option: Dictionary in options: texts.append(option.text)
			var answer := await dialog.ask(speaker, line.ask.words, texts)
			if answer == Dialog.NO_ANSWER: return
			await _follow(options[answer], player, dialog)
		await _follow({"learn": line.get("learn", []), "gives": line.get("gives", false)}, player, dialog)
		return


func _follow(line: Dictionary, player: Player, dialog: Dialog):
	await dialog.say(speaker, PackedStringArray(line.get("say", [])))
	player.journal.learn(line.get("learn", []))
	if not line.get("gives", false) or is_taken: return
	is_taken = true
	Sound.play(&"quest")
	if reward: player.receive(reward)
	collected.emit()
