class_name Mounds extends Node2D

# Shows loose earth over every body under the ground of a space, or around what lies flat on top of it

const TEXTURE = preload("res://assets/art/mound.png")
const TEXTURE_AROUND = preload("res://assets/art/mound_around.png")

var _space: Space
var _sprites: Dictionary[int, Sprite2D] = {} # By the body's instance id. One for each, so none slides over to another


func _init(space: Space) -> void:
	_space = space
	y_sort_enabled = true


func _process(_delta: float) -> void:
	update()


# Also before the space is seen for the first time
func update():
	for id: int in _sprites.keys():
		var body := instance_from_id(id) as Body
		if body and body.is_buried and body.space == _space: continue
		_sprites[id].queue_free()
		_sprites.erase(id)
	for body in _space.bodies: if body.is_buried: _show_over(body)


# Sorted like something flat
func _show_over(body: Body):
	var place := body.global_position + Vector2(0, body.elevation + 0.5 - BodyVisual.FLAT_SORTING)
	var id := body.get_instance_id()
	var is_new := not _sprites.has(id)
	if is_new:
		_sprites[id] = Sprite2D.new()
		add_child(_sprites[id])
	var sprite := _sprites[id]
	sprite.texture = TEXTURE_AROUND if _is_covered(body) else TEXTURE
	var has_jumped := sprite.global_position.distance_to(place) > Space.TILE / 2.0
	sprite.global_position = place
	sprite.offset.y = BodyVisual.FLAT_SORTING - 2.0 * body.elevation - 0.5
	if is_new or has_jumped: sprite.reset_physics_interpolation()


# By something flat, such as a pressure plate
func _is_covered(body: Body) -> bool:
	var cell := _space.cell_at(body.global_position)
	return _space.bodies.any(func(other: Body) -> bool: return not other.is_buried and other.visual and other.visual.is_flat and _space.cell_at(other.global_position) == cell)
