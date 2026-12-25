class_name Spitter extends Body

# A stone face in the wall that fires straight ahead, again and again. Whatever is solid stops its shots, such as a
# block pushed along in front of her. Its eyes light up a moment before

const WARNING_SECONDS = 0.4 # Placeholder

@export var shot: ShotData
@export var way := Vector2i.DOWN
@export var seconds := 1.4 # Between shots, placeholder
@export var triggers: Array[Trigger] = [] # Only fires while all of them are on. Without any it always does

var _left := 0.0


func _ready() -> void:
	_left = seconds


func _decide(delta: float):
	if not triggers.all(func(trigger: Trigger) -> bool: return trigger.is_on):
		_left = seconds
		_show(false)
		return
	_left -= delta
	_show(_left <= WARNING_SECONDS)
	if _left > 0.0: return
	_left = seconds
	Sound.play(&"shot")
	var mouth := global_position + Vector2(way) * footprint / 2.0
	space.add_child(EnemyShot.new(shot, space, mouth + Vector2(way) * EnemyShot.SIZE, elevation, Vector2(way)))


# It belongs to the wall
func can_be_lifted() -> bool:
	return false


func _show(is_ready: bool):
	if visual: visual.first_animation = "on" if is_ready else "off"
