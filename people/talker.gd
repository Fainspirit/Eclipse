class_name Talker extends Body

# Someone who talks when the player uses the pick up button in front of them

@export var speaker := "" # Their name, above what they say
@export var look := "villager": set = _set_look # Folder in assets/art
@export var words: PackedStringArray = [] # One box each. What they think, without any
@export var hint_for := "" # What their words lead to, for those that are a hint: a spell, or the id of a location. A run may change the words


func is_usable() -> bool:
	return true


func be_used(user: Body, dialog: Control):
	var said := (user as Player).journal.hear(hint_for, words) if hint_for else words
	await (dialog as Dialog).say(speaker, said if said else PackedStringArray([thought]))


func _set_look(value: String):
	look = value
	if visual and look: visual.animations_folder = "res://assets/art/" + look
