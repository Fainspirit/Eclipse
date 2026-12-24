class_name Scarab extends Enemy

# Waits buried until the target is near, and wakes those around it as it bursts out. Blowing hurts it

@export var wake_distance := 112.0 # Pixels, placeholder
@export var group_distance := 96.0 # Pixels to the others it wakes, placeholder

var _has_dug := false


func start_over():
	super()
	_has_dug = false


func burst_out():
	if not is_buried: return
	unearth()
	Sound.play(&"jump")
	for body in space.bodies:
		if body is Scarab and body.global_position.distance_to(global_position) <= group_distance: body.burst_out()


func push(push_velocity: Vector2, strength := Weight.NORMAL, is_blowing := false):
	super(push_velocity, strength, is_blowing)
	if is_blowing: hurt(WEAKNESS_DAMAGE)


func _decide(delta: float):
	if not _has_dug and is_grounded:
		_has_dug = true
		bury()
	if not is_buried: super(delta)


func _tick_burial(delta: float):
	var target := find_target()
	if target and global_position.distance_to(target.global_position) <= wake_distance: burst_out()
	else: super(delta)
