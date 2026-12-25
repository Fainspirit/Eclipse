class_name FallingEmber extends Body

# Comes down from the ceiling and bursts. Only its shadow shows where. Hangs still while whoever threw it is stopped in time

@export var shot: ShotData # What flies out of it, to all sides
@export var count := 4
@export var fall_speed := 190.0 # Pixels per second, placeholder

var thrower: Body


func _decide(delta: float):
	if is_instance_valid(thrower) and thrower.is_stopped(): return
	elevation = maxf(elevation - fall_speed * delta, 0.0)
	if elevation > 0.0: return
	Sound.play(&"fire")
	for i in count: space.add_child(EnemyShot.new(shot, space, global_position, 0.0, Vector2.from_angle(TAU * (i + 0.5) / count)))
	queue_free()
