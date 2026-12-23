class_name StatusData extends Resource

# Something that changes a body for a while. Each field is one possible change; the defaults
# change nothing. The time left is kept on the body

enum WeightChange { KEEP, LIGHT, NORMAL, HEAVY }
enum Mood { NONE, FRIENDLY }

@export var title := ""
@export var seconds := 4.0 # 0: until something removes it
@export var tint := Color.WHITE
@export var effect: Texture2D # Loops over the body: square frames from left to right
@export var ended_by: Array[Element.Kind] = []

@export_group("Stops")
@export var stops_acting := false
@export var stops_time := false # Pushes are saved up and released at the end

@export_group("Body")
@export var weight := WeightChange.KEEP
@export var is_solid := false
@export var is_slippery := false # Pushes don't slow down
@export var is_wet := false # Conducts sparks and doesn't catch fire
@export var speed_factor := 1.0
@export var damage_per_second := 0.0
@export var can_swim := false
@export var lift := 0.0 # Pixels to hover above the ground
@export var glow := 0.0 # Pixels of light around the body
@export var reveals := false # Its light shows what is hidden

@export_group("Behavior")
@export var is_unseen := false
@export var mood := Mood.NONE
