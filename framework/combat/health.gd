class_name Health
extends Node

signal changed(current: int, maximum: int)
signal died

@export var maximum := 3
@export var remove_owner_on_death := false

@onready var current := maximum

func damage(amount: int) -> void:
	if current <= 0: return
	current = maxi(0, current - amount)
	changed.emit(current, maximum)
	if current > 0: return
	died.emit()
	if remove_owner_on_death: owner.queue_free()

func heal(amount: int) -> void:
	if current <= 0: return
	current = mini(maximum, current + amount)
	changed.emit(current, maximum)
