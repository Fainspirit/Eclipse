class_name QuestGiver extends Talker

# Asks for something and gives a reward for it, once. Quests come from data/quests.json. Hears of everything
# that is done in the world through its group: `note` with a kind of deed and what it was done to

signal collected

const GROUP = &"quest_givers"
const FILE = "res://people/data/quests.json"
const NEW = preload("res://assets/art/ui/quest_new.png")
const DONE = preload("res://assets/art/ui/quest_done.png")
const SIGN_HEIGHT = 40.0 # Pixels above the ground
const SIGN_BOB = 2.0

static var _quests: Dictionary = {} # By name

@export var quest := "" # Which one
@export var what := "" # In place of the quest's own, for ones that fit anything
@export var count := 0
@export var reward: Reward # Null when someone else decides what it gives, such as a run

var has_started := false
var progress := 0
var is_taken := false

var _data: Dictionary
var _sign := Sprite2D.new()
var _age := 0.0


static func all() -> Dictionary:
	if not _quests: for entry in JSON.parse_string(FileAccess.get_file_as_string(FILE)): _quests[entry.name] = entry
	return _quests


func _ready() -> void:
	_data = all()[quest]
	if not what: what = _data.get("what", "")
	if not count: count = int(_data.get("count", 1))
	if not speaker: speaker = _data.get("speaker", "")
	add_to_group(GROUP)
	visual.add_child(_sign)


func to_data() -> Dictionary:
	return {"has_started": has_started, "progress": progress, "is_taken": is_taken} if has_started or progress or is_taken else {}


func load_data(data: Dictionary):
	has_started = data.get("has_started", false)
	progress = int(data.get("progress", 0))
	is_taken = data.get("is_taken", false)


func clear_reward():
	reward = null


func mark_collected():
	is_taken = true


# For a list of what is left to do
func task() -> String:
	var line := _fill(_data.task)
	return line if _data.kind == "pay" or count == 1 else "%s: %d of %d" % [line, mini(progress, count), count]


func wants_scales() -> bool:
	return _data.kind == "pay"


func is_complete() -> bool:
	return progress >= count


# Things can be found before anyone asks for them
func note(kind: String, thing: String):
	if kind == _data.kind and thing == what and (has_started or kind == "fetch"): progress += 1


func be_used(user: Body, box: Control):
	var player := user as Player
	var dialog := box as Dialog
	if await _tell_aside(player, dialog): return
	if is_taken:
		await dialog.say(speaker, [_fill(_data.after)])
		return
	if not has_started:
		has_started = true
		var pages: PackedStringArray
		for page in _data.ask: pages.append(_fill(page))
		await dialog.say(speaker, pages)
	elif not is_complete() and _data.kind != "pay": await dialog.say(speaker, [_fill(_data.wait)])
	if _data.kind == "pay" and not is_complete() and not await _get_paid(player, dialog) or not is_complete(): return
	await dialog.say(speaker, [_fill(_data.done)])
	is_taken = true
	player.journal.give_back(what)
	Sound.play(&"quest")
	if reward: player.receive(reward)
	collected.emit()


func _get_paid(player: Player, dialog: Dialog) -> bool:
	var no: Array[int] = []
	if player.scales < count: no.append(0)
	if await dialog.ask(speaker, _fill(_data.wait), ["Give %d golden scales" % count, "Not now"], no) != 0: return false
	player.add_scales(-count)
	progress = count
	return true


func _decide(delta: float):
	_age += delta
	_sign.visible = not is_taken and (not has_started or is_complete())
	_sign.texture = DONE if is_complete() else NEW
	_sign.position.y = -SIGN_HEIGHT + SIGN_BOB * sin(_age * 4.0)


# Names of enemies become words: bog_frog, bog frogs
func _fill(text: String) -> String:
	return text.replace("{count}", str(count)).replace("{what}", what.replace("_", " ")).replace("{s}", "" if count == 1 else "s")
