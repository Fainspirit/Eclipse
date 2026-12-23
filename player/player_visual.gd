class_name PlayerVisual extends BodyVisual

# Picks the player's animation from what the player is doing

const STRIDE = 72.0 # Pixels walked per round of the walking animation, placeholder
const BLINK_EVERY = 3.5 # Seconds, placeholder
const BLINK_SECONDS = 0.12
const DEATH_SPEED = 9.0 # Frames per second, placeholder
const PANIC_SPEED = 14.0 # Frames per second, placeholder
const DRAGON_SECONDS = 1.0 # Per round of its animations, placeholder
const CAST_SPEED = 20.0 # Frames per second, for all of it to fit in a cast

var _walked := 0.0 # Pixels
var _stood := 0.0 # Seconds


func _animate(body: Body):
	var player := body as Player
	var is_walking := player.direction != Vector2.ZERO and player.last_motion != Vector2.ZERO
	var is_moving := is_walking or player.is_leaning()
	var seconds := get_physics_process_delta_time()
	_walked += maxf(player.last_motion.length(), Body.NUDGE_SPEED * seconds) if is_moving else -_walked
	_stood = 0.0 if is_moving else _stood + seconds
	var is_carrying := is_instance_valid(player.carrying)
	var stride := fmod(_walked / STRIDE, 1.0)
	if player.is_struggling(): play("drown", PANIC_SPEED)
	elif player.is_dragon():
		var beat := fmod(Engine.get_physics_frames() * seconds / DRAGON_SECONDS, 1.0)
		play_at("dragon_swim" if player.is_swimming() else "dragon", stride if is_moving and not player.is_swimming() else beat)
	elif player.is_sinking(): play("fall")
	elif player.is_dead(): play("die", DEATH_SPEED, false)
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
