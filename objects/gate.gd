class_name Gate extends Body

# Open while all its triggers are on

@export var triggers: Array[Trigger] = []


func _ready() -> void:
	for trigger in triggers: trigger.changed.connect(_on_trigger_changed)


func _on_trigger_changed(_is_on: bool):
	var is_open := triggers.all(func(trigger: Trigger) -> bool: return trigger.is_on)
	is_always_solid = not is_open
	visible = not is_open
