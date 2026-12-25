class_name QuestTrigger extends Trigger

# On once a quest is done, for what someone opens instead of giving something, such as the gate before a chest. The
# quest giver is in the same world. Can't be seen

@export var giver: QuestGiver


func settle():
	_decide(0.0)


func _decide(_delta: float):
	is_on = is_instance_valid(giver) and giver.is_taken
