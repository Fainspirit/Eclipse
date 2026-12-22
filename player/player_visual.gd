class_name PlayerVisual extends BodyVisual

# Picks the player's frame from what the player is doing. The sheet has one row per direction
# (down, up, right) and one column per Pose

enum Pose { STAND, STEP_LEFT, STEP_RIGHT, SWING, CAST, JUMP, HURT, BLINK }

const WALK: Array[Pose] = [Pose.STEP_LEFT, Pose.STAND, Pose.STEP_RIGHT, Pose.STAND]
const STEP_LENGTH = 9.0 # Pixels walked per frame, placeholder
const BLINK_EVERY = 3.5 # Seconds, placeholder
const BLINK_SECONDS = 0.12

var _row := 0
var _walked := 0.0 # Pixels
var _stood := 0.0 # Seconds


func show_body(body: Body, surface_height: float):
	super(body, surface_height)
	var player := body as Player
	var is_walking := player.direction != Vector2.ZERO and player.last_motion != Vector2.ZERO
	_walked = _walked + player.last_motion.length() if is_walking else 0.0
	_stood = 0.0 if is_walking else _stood + get_physics_process_delta_time()
	_sprite.frame_coords = Vector2i(_pose_of(player, is_walking), _row)


func show_facing(facing: Vector2):
	_sprite.flip_h = facing == Vector2.LEFT
	match facing:
		Vector2.DOWN: _row = 0
		Vector2.UP: _row = 1
		_: _row = 2


func _pose_of(player: Player, is_walking: bool) -> Pose:
	if player.is_hurt(): return Pose.HURT
	if player.weapon.is_swinging(): return Pose.SWING
	if player.is_casting: return Pose.CAST
	if not player.is_grounded: return Pose.JUMP
	if is_walking: return WALK[int(_walked / STEP_LENGTH) % WALK.size()]
	return Pose.BLINK if fmod(_stood, BLINK_EVERY) > BLINK_EVERY - BLINK_SECONDS else Pose.STAND
