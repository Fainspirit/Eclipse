class_name Talker extends Body

# Someone who talks when the player uses the pick up button in front of them

@export var speaker := "" # Their name, above what they say
@export var look := "villager": set = _set_look # Folder in assets/art
@export var words: PackedStringArray = [] # One box each. What they think, without any


func is_usable() -> bool:
	return true


func be_used(_player: Body, dialog: Control):
	await (dialog as Dialog).say(speaker, words if words else PackedStringArray([thought]))


func _set_look(value: String):
	look = value
	if visual: visual.animations_folder = "res://assets/art/" + look
