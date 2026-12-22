extends Control

# The background behind menus and messages


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), UiColors.MENU_BACKGROUND)
