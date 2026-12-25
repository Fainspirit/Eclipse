@abstract class_name Seed extends Body

# Grows into something with Grow, and is a seed again once that is gone. Works lying around
# or under the ground

var is_grown := false

var _was_buried := false
var _was_fixed := false


# Hook: returns whether there was a place to grow
@abstract func _grow() -> bool


# Hook: whether what it grew into is still there
@abstract func _is_growth_there() -> bool


# Hook: removes what is left of it
@abstract func _wither()


func can_crush() -> bool:
	return false


func _decide(_delta: float):
	if is_grown and not _is_growth_there(): _become_seed()


func _on_touched(element: Element.Kind):
	if element == Element.Kind.GROWTH and not is_grown and _grow(): _become_plant()
	elif element in [Element.Kind.FIRE, Element.Kind.DECAY] and is_grown: _become_seed()


func _become_plant():
	is_grown = true
	_was_fixed = is_fixed
	is_fixed = true
	_was_buried = is_buried
	is_buried = false
	visual.first_animation = "grown"


func _become_seed():
	_wither()
	is_grown = false
	is_fixed = _was_fixed
	is_buried = _was_buried
	visual.first_animation = "idle"


# What it grew into holds on to what is around it
func can_be_lifted() -> bool:
	return not is_grown
