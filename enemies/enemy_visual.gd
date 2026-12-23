class_name EnemyVisual extends BodyVisual

# Picks an enemy's animation from what it is doing. Stands still while it can't act


func _animate(body: Body):
	var enemy := body as Enemy
	if enemy.hurtbox.is_invulnerable() and has_animation("hurt"): play("hurt", frames_per_second, false)
	elif not enemy.can_act(): return
	elif enemy.direction != Vector2.ZERO and has_animation("walk"): play("walk")
	else: play(first_animation)
