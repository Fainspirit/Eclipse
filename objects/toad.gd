class_name Toad extends Body

# A great toad that sits where it is. Frozen, it is a weight that slides like any block of ice. Warmed, it remembers
# where it sits and is back there, so it can never be pushed somewhere for good


func _on_touched(element: Element.Kind):
	if element == Element.Kind.FIRE: go_home()
