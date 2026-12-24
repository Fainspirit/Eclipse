class_name BurrowState extends AttackState

# Goes under the ground and comes out near the target. A mound shows where

@export var seconds := 1.1 # Under the ground, placeholder
@export var nearest := 1.5 # Tiles from the target
@export var furthest := 4.0


func _strike(enemy: Enemy) -> bool:
	var target := enemy.find_target()
	var place := enemy.find_place_near(target.global_position, nearest, furthest) if target else Vector2.INF
	enemy.bury(seconds * enemy.haste())
	if enemy.is_buried and place != Vector2.INF: enemy.teleport(place, enemy.elevation)
	return false
