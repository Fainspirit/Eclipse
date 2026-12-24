class_name FadeState extends AttackState

# Fades away, where nothing can touch it, and appears elsewhere near the target

@export var seconds := 0.9 # Until it is back, placeholder
@export var nearest := 2.0 # Tiles from the target
@export var furthest := 4.5

var _has_moved := false


func exit(actor: Actor):
	_show(actor as Enemy, false)
	super(actor)


func _strike(enemy: Enemy) -> bool:
	_has_moved = false
	_show(enemy, true)
	return true


# Out in the first half, in again in the second
func _go_on(enemy: Enemy, _delta: float) -> bool:
	var progress := _age / seconds
	enemy.pose_progress = minf(progress, 1.0 - progress) * 2.0
	if progress > 0.5 and not _has_moved:
		_has_moved = true
		var target := enemy.find_target()
		var place := enemy.find_place_near(target.global_position, nearest, furthest) if target else Vector2.INF
		if place != Vector2.INF: enemy.teleport(place, enemy.elevation)
	return progress < 1.0


func _rest(enemy: Enemy):
	super(enemy)
	_show(enemy, false)


func _show(enemy: Enemy, is_faded: bool):
	enemy.pose_progress = 0.0 if is_faded else -1.0
	enemy.hurtbox.is_dodging = is_faded
	enemy.hitbox.is_active = not is_faded
