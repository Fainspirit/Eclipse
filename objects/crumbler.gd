class_name Crumbler extends Body

# Something in the way that only certain elements take down, such as sodden roots that fire can't take hold of

@export var crumbles_by: Array[Element.Kind] = []


func _on_touched(element: Element.Kind):
	if element in crumbles_by: seconds_left = minf(seconds_left, CRUMBLE_SECONDS)


# It belongs to the wall
func can_be_lifted() -> bool:
	return false
