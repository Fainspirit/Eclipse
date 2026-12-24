class_name Talker extends Body

# Someone who talks when the player uses the pick up button in front of them

@export var speaker := "" # Their name, above what they say
@export var look := "villager": set = _set_look # Folder in assets/art
@export var words: PackedStringArray = [] # One box each. What they think, without any
@export var hint_for := "" # What their words lead to, for those that are a hint: a spell, or the id of a location. A run may change the words
@export var aside := "" # A part in a story, as "story/part", for someone with words or a quest of their own. Said instead while a line fits


func is_usable() -> bool:
	return true


func be_used(user: Body, dialog: Control):
	if await _tell_aside(user as Player, dialog as Dialog): return
	var said := (user as Player).journal.hear(hint_for, words) if hint_for else words
	await (dialog as Dialog).say(speaker, said if said else PackedStringArray([thought]))


# Lines as in StoryTeller, without questions or rewards. False when none fits now
func _tell_aside(player: Player, dialog: Dialog) -> bool:
	if not aside: return false
	for line: Dictionary in StoryTeller.all()[aside.get_slice("/", 0)].people[aside.get_slice("/", 1)].lines:
		if not player.journal.fits(line.get("if", [])): continue
		await dialog.say(speaker, PackedStringArray(line.say))
		player.journal.learn(line.get("learn", []))
		return true
	return false


func _set_look(value: String):
	look = value
	if visual and look: visual.animations_folder = "res://assets/art/" + look
