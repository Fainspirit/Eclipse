class_name Gate extends Body

# Open while all its triggers are on

const SECONDS = 0.4 # To open or close, placeholder

@export var triggers: Array[Trigger] = []

var openness := 0.0 # From 0 to 1, only for show


func _ready() -> void:
	for trigger in triggers: trigger.changed.connect(_on_trigger_changed)


func _decide(delta: float):
	openness = move_toward(openness, 0.0 if is_always_solid else 1.0, delta / SECONDS)
	visible = openness < 1.0


func _on_trigger_changed(_is_on: bool):
	var is_open := triggers.all(func(trigger: Trigger) -> bool: return trigger.is_on)
	is_always_solid = not is_open
