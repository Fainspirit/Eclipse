class_name ActorSprite
extends Sprite2D
## Shows the way a mover faces and blinks while invulnerable. With 3 frames they are
## down, up and right (mirrored for left); with 1 frame it never turns.

@export var mover: Mover
@export var hurtbox: Hurtbox

func _physics_process(_delta: float) -> void:
	visible = not hurtbox.is_invulnerable() or Engine.get_physics_frames() % 8 < 4
	if hframes < 3: return
	flip_h = mover.facing == Vector2.LEFT
	match mover.facing:
		Vector2.DOWN: frame = 0
		Vector2.UP: frame = 1
		_: frame = 2
