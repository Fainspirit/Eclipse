extends Node2D

# Connects the player, world and HUD

@export var player: Actor
@export var hud: Hud


func _ready() -> void:
	player.health.changed.connect(hud.show_health)
	player.health.died.connect(_on_player_died)
	hud.show_health(player.health.current, player.health.maximum)


# Deferred, because the player is still in the middle of its tick
func _on_player_died():
	get_tree().reload_current_scene.call_deferred()
