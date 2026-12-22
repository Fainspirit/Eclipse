class_name ActorSprite extends Sprite2D

# Draws an actor. With three frames they are down, up and right (mirrored for left); with
# one frame it never turns

const DIRECTION_FRAMES = 3
const BLINK_TICKS = 4 # How long each half of a blink lasts, placeholder


func show_facing(facing: Vector2):
	if hframes < DIRECTION_FRAMES: return
	flip_h = facing == Vector2.LEFT
	match facing:
		Vector2.DOWN: frame = 0
		Vector2.UP: frame = 1
		_: frame = 2


func blink(is_blinking: bool):
	visible = not is_blinking or Engine.get_physics_frames() % (BLINK_TICKS * 2) < BLINK_TICKS
