class_name HiddenBlock extends Body

# Not there until revealed

const SECONDS = 8.0 # Placeholder

var _shown_left := 0.0


func _ready() -> void:
	_show_for(0.0)


func _decide(delta: float):
	if _shown_left > 0.0: _show_for(_shown_left - delta)


func _on_touched(element: Element.Kind):
	if element == Element.Kind.REVEAL: _show_for(SECONDS)


func _show_for(seconds: float):
	_shown_left = seconds
	visible = seconds > 0.0
	is_always_solid = visible
