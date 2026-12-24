class_name Gate extends Body

# Open while all its triggers are on, or from then on

const SECONDS = 0.4 # To open or close, placeholder

@export var triggers: Array[Trigger] = []
@export var stays_open := false # Once it was open

var openness := 0.0 # From 0 to 1, only for show


func _ready() -> void:
	for trigger in triggers: trigger.changed.connect(_on_trigger_changed)


func to_data() -> Dictionary:
	return {"is_open": true} if stays_open and not is_always_solid else {}


func load_data(data: Dictionary):
	if data.get("is_open", false): is_always_solid = false


func _decide(delta: float):
	openness = move_toward(openness, 0.0 if is_always_solid else 1.0, delta / SECONDS)
	visible = openness < 1.0


func _on_trigger_changed(_is_on: bool):
	if stays_open and not is_always_solid: return
	var is_open := triggers.all(func(trigger: Trigger) -> bool: return trigger.is_on)
	if is_open == is_always_solid: Sound.play(&"gate")
	is_always_solid = not is_open
