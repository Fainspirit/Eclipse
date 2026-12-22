class_name Enemy extends Actor

# Base for enemies. Disappears when it dies


func _on_died():
	queue_free()
