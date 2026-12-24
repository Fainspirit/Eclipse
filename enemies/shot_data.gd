class_name ShotData extends Resource

# Something an enemy fires

@export var texture: Texture2D # Square frames from left to right, pointing right
@export var attack: AttackData
@export var speed := 150.0 # Pixels per second, placeholder
@export var reach := 300.0 # Pixels, placeholder
@export var element := Element.Kind.NONE
@export var status: StatusData # For whoever it touches. Nothing without one
