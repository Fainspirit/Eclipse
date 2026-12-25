class_name Ingot extends Body

# A lump of iron from the fire. While it is hot nobody can push it by hand, and it melts the ice it lies on. Cold or water
# make it a block; frozen it slides, but stays heavy enough for a pressure plate

const GLOW = 56.0 # Pixels, placeholder

@export var is_hot := true

var _was_hot := false # At the start


func _ready() -> void:
	_was_hot = is_hot
	_set_hot(is_hot)


func can_be_nudged() -> bool:
	return not is_hot and super()


func save_step(way: Vector2):
	if not is_hot: super(way)


# Fresh from the fire again
func go_home():
	super()
	_set_hot(_was_hot)


func _decide(_delta: float):
	if is_hot and stands_on(Space.Ground.ICE): space.touch_ground(space.cell_at(global_position), Element.Kind.FIRE)


func _on_touched(element: Element.Kind):
	if element == Element.Kind.FIRE: _set_hot(true)
	elif element in [Element.Kind.COLD, Element.Kind.WATER] and is_hot:
		_set_hot(false)
		Sound.play(&"water")


func _set_hot(value: bool):
	is_hot = value
	glow = GLOW if is_hot else 0.0
	visual.first_animation = "hot" if is_hot else "cold"
