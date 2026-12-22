extends Node2D

@export var player_health: Health

func _ready() -> void:
	player_health.died.connect(get_tree().reload_current_scene.call_deferred)
