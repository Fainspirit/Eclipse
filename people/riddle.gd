class_name Riddle extends Trigger

# A stone face that asks for a word, and is on once it heard the right one. What it thinks may give it away.
# A wrong word can cost something: it thinks of another one, or she is sent back to where she came in

signal sent_back # She is to go back to where she came into the room. The World does that

@export var speaker := "Stone face"
@export var words := ""
@export var options: PackedStringArray = []
@export var right := 0
@export var other_rights: PackedInt32Array # Each wrong word moves on to the next of these, and round again
@export var other_thoughts: PackedStringArray # What it thinks then, one for each
@export var sends_back := false # After a wrong word
@export var wrong_words := "No."
@export var right_words := "Yes."
@export var forgets: Array[Trigger] = [] # Off again after a wrong word here, such as other faces of a row

var _wrong := 0 # Words so far
var _first_thought := ""


func to_data() -> Dictionary:
	return {"is_on": true} if is_on else {}


func load_data(data: Dictionary):
	is_on = data.get("is_on", false)


func is_usable() -> bool:
	return true


func be_used(_player: Body, box: Control):
	var dialog := box as Dialog
	if is_on:
		await dialog.say(speaker, [right_words])
		return
	var answer := await dialog.ask(speaker, words, options)
	if answer == Dialog.NO_ANSWER: return
	await dialog.say(speaker, [right_words if answer == wanted() else wrong_words])
	hear(answer)


# The option it wants now
func wanted() -> int:
	var turn := _wrong % (other_rights.size() + 1)
	return right if turn == 0 else other_rights[turn - 1]


# One of the options was said
func hear(answer: int):
	is_on = answer == wanted()
	if is_on: return
	Sound.play(&"refuse")
	if not _first_thought: _first_thought = thought
	_wrong += 1
	var turn := _wrong % (other_rights.size() + 1)
	if other_thoughts: thought = _first_thought if turn == 0 else other_thoughts[turn - 1]
	for other in forgets: other.reset()
	if sends_back: sent_back.emit()
