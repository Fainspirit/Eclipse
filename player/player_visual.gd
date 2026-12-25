class_name PlayerVisual extends BodyVisual

# Picks the player's animation from what the player is doing

const STRIDE = 72.0 # Pixels walked per round of the walking animation, placeholder
const BLINK_EVERY = 3.5 # Seconds, placeholder
const BLINK_SECONDS = 0.12
const DEATH_SPEED = 9.0 # Frames per second, placeholder
const PANIC_SPEED = 14.0 # Frames per second, placeholder
const SWIM_SPEED = 8.0 # Frames per second, placeholder
const CAST_SPEED = 20.0 # Frames per second, for all of it to fit in a cast

@export_dir var sea_folder := "" # Her animations as a sea dragon

var _usual_animations: Dictionary[String, Texture2D] = {}
var _sea_animations: Dictionary[String, Texture2D] = {}
var _walked := 0.0 # Pixels
var _stood := 0.0 # Seconds


func _ready() -> void:
	super()
	_usual_animations = _animations
	_sea_animations = _load_animations(sea_folder)


func _animate(body: Body):
	var player := body as Player
	_wear(_sea_animations if player.is_sea_dragon() else _usual_animations)
	var is_walking := player.direction != Vector2.ZERO and player.last_motion != Vector2.ZERO
	var is_moving := is_walking or player.is_leaning()
	var seconds := get_physics_process_delta_time()
	_walked += maxf(player.last_motion.length(), Body.NUDGE_SPEED * seconds) if is_moving else -_walked
	_stood = 0.0 if is_moving else _stood + seconds
	var is_carrying := is_instance_valid(player.carrying)
	var stride := fmod(_walked / STRIDE, 1.0)
	if player.is_struggling(): play("drown", PANIC_SPEED)
	elif player.is_swimming(): play("swim", SWIM_SPEED)
	elif player.is_sinking(): play("fall")
	elif player.is_dead(): play("die", DEATH_SPEED, false)
	elif player.is_holding_up: play("carry_idle")
	elif player.is_hurt(): play("hurt", 10.0, false)
	elif player.is_rolling(): play_at("roll", player.roll_progress())
	elif player.weapon.is_swinging(): play_at("swing", player.weapon.progress())
	elif player.is_casting: play("cast", CAST_SPEED, false)
	elif is_carrying and is_moving: play_at("carry_walk", stride)
	elif is_carrying: play("carry_idle")
	elif not player.is_grounded: play("fall")
	elif player.is_leaning(): play_at("push", stride)
	elif is_walking: play_at("walk", stride)
	else: _stand()


# The eyes close for a moment, while the rest goes on
func _stand():
	var is_blinking := fmod(_stood, BLINK_EVERY) > BLINK_EVERY - BLINK_SECONDS
	play_at("blink" if is_blinking else "idle", fmod(_stood * frames_per_second / 8.0, 1.0))
