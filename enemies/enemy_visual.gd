class_name EnemyVisual extends BodyVisual

# Picks an enemy's animation from what it is doing. Stands still while it can't act, unless it has a pose for that


func _animate(body: Body):
	var enemy := body as Enemy
	var look := enemy.look()
	if not enemy.can_act() and has_animation(enemy.helpless_pose()): play(enemy.helpless_pose())
	elif enemy.hurtbox.is_invulnerable() and has_animation("hurt"): play(_looking("hurt", look), frames_per_second, false)
	elif not enemy.can_act(): return
	elif enemy.pose and has_animation(enemy.pose):
		if enemy.pose_progress >= 0.0: play_at(_looking(enemy.pose, look), enemy.pose_progress)
		else: play(_looking(enemy.pose, look))
	elif enemy.direction != Vector2.ZERO and has_animation("walk"): play(_looking("walk", look))
	else: play(_looking(first_animation, look))


func _looking(animation: String, look: StringName) -> String:
	var other := "%s_%s" % [animation, look]
	return other if has_animation(other) else animation
