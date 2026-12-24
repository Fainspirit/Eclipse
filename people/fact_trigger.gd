class_name FactTrigger extends Trigger

# Ties triggers to stories: on once the journal has all the facts, and tells it facts once all other triggers are on. Can't be seen

@export var facts: PackedStringArray = [] # As in Journal.fits
@export var triggers: Array[Trigger] = []
@export var teaches: PackedStringArray = []


func _decide(_delta: float):
	for body in space.bodies:
		if body is not Player: continue
		var journal: Journal = body.journal
		if triggers and not journal.fits(Array(teaches)) and triggers.all(func(trigger: Trigger) -> bool: return trigger.is_on): journal.learn(Array(teaches))
		if facts: is_on = journal.fits(Array(facts))
