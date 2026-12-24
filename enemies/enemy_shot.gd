class_name EnemyShot extends Node2D

# Flies straight ahead at the height of who fired it, until it touches a target, a wall or its reach

const LAYER = 8 # Physics layer 4, enemy attacks
const SIZE = 10.0 # Pixels
const FRAMES_PER_SECOND = 12.0
const HEIGHT = 8.0 # Pixels its picture is above the ground

var _data: ShotData
var _space: Space
var _way: Vector2
var _elevation: float
var _left: float # Pixels
var _hitbox := Hitbox.new()
var _sprite := Sprite2D.new()
var _age := 0.0
var _is_over := false


func _init(data: ShotData, space: Space, point: Vector2, elevation: float, way: Vector2) -> void:
	_data = data
	_space = space
	_way = way
	_elevation = elevation
	_left = data.reach
	position = point - space.global_position + Vector2(0, elevation + 1.0) # For y-sorting


func _ready() -> void:
	var shape := CollisionShape2D.new()
	shape.shape = CircleShape2D.new()
	shape.shape.radius = SIZE / 2.0
	_hitbox.add_child(shape)
	_hitbox.collision_layer = LAYER
	_hitbox.collision_mask = 0
	_hitbox.monitoring = false
	_hitbox.attack = _data.attack
	_hitbox.element = _data.element
	_hitbox.elevation = _elevation
	_hitbox.position.y = -_elevation
	add_child(_hitbox)
	_sprite.texture = _data.texture
	_sprite.hframes = Effect.frames_of(_data.texture)
	_sprite.rotation = _way.angle()
	_sprite.position.y = -2.0 * _elevation - HEIGHT
	add_child(_sprite)


func _physics_process(delta: float) -> void:
	if _is_over: # A tick later, so the hit was noticed
		queue_free()
		return
	_age += delta
	_sprite.frame = int(_age * FRAMES_PER_SECOND) % _sprite.hframes
	position += _way * _data.speed * delta
	_left -= _data.speed * delta
	var point := global_position - Vector2(0, _elevation + 1.0)
	var cell := _space.cell_at(point)
	if _left <= 0.0 or not _space.has_cell(cell) or _space.ground_at(cell) == Space.Ground.WALL or _space.height_at(cell) > _elevation + Space.STEP:
		queue_free()
		return
	for body in _space.bodies_in(Rect2(point - Vector2.ONE * SIZE / 2.0, Vector2.ONE * SIZE), _elevation, _elevation + SIZE):
		if body.is_in_group(Enemy.TARGET_GROUP):
			_is_over = true
			if _data.status and body is Actor and not body.hurtbox.is_dodging: body.add_status(_data.status)
		elif body.is_solid() and body is not Actor: queue_free()
