class_name ChannelRail extends Node2D

# The picture of one cell of the track a sliding piece runs on

const SHEET = preload("res://assets/art/channels/rail.png")

var _is_upright: bool
var _elevation: float


func _init(is_upright: bool, elevation: float) -> void:
	_is_upright = is_upright
	_elevation = elevation


func _ready() -> void:
	var sorted := Sprite2D.new()
	sorted.texture = SHEET
	sorted.hframes = 2
	sorted.frame = 1 if _is_upright else 0
	# Sorted as flat things are, further north than what stands on it
	position.y -= BodyVisual.FLAT_SORTING + 1.0 - _elevation
	sorted.position.y = BodyVisual.FLAT_SORTING + 1.0 - 2.0 * _elevation
	add_child(sorted)
