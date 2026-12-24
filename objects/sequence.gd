class_name Sequence extends Trigger

# On once its parts were turned on in their order. A wrong one turns all of them off. Can't be seen

@export var parts: Array[Trigger] = []

var _is_resetting := false


func _ready() -> void:
	for part in parts: part.changed.connect(_on_part_changed.bind(part))


func to_data() -> Dictionary:
	return {"is_on": true} if is_on else {}


func load_data(data: Dictionary):
	is_on = data.get("is_on", false)


func _on_part_changed(_is_part_on: bool, part: Trigger):
	if is_on or _is_resetting or not part.is_on: return
	var before := parts.slice(0, parts.find(part))
	if before.any(func(other: Trigger) -> bool: return not other.is_on):
		_is_resetting = true
		for other in parts: other.reset()
		_is_resetting = false
		Sound.play(&"refuse")
	elif part == parts.back():
		is_on = true
		Sound.play(&"quest")
