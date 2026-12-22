class_name StatusData extends Resource

# Something that changes a body for a while. Each field is one possible change; the defaults
# change nothing. The time left is kept on the body

enum WeightChange { KEEP, LIGHT, NORMAL, HEAVY }
enum Mood { NONE, FRIENDLY, AFRAID, ANGRY }

@export var title := ""
@export var seconds := 4.0
@export var tint := Color.WHITE

@export_group("Stops")
@export var stops_walking := false
@export var stops_acting := false
@export var stops_time := false # Pushes are saved up and released at the end
@export var ends_on_hit := false
@export var ends_in_fire := false

@export_group("Body")
@export var weight := WeightChange.KEEP
@export var is_solid := false
@export var is_slippery := false # Pushes don't slow down
@export var is_bouncy := false
@export var size_factor := 1.0
@export var speed_factor := 1.0
@export var fall_factor := 1.0
@export var damage_factor := 1.0 # Of damage taken
@export var damage_per_second := 0.0
@export var lift := 0.0 # Pixels to hover above the ground
@export var glow := 0.0 # Pixels of light around the body

@export_group("Behavior")
@export var is_unseen := false
@export var mood := Mood.NONE
@export var freezes_water := false
@export var weapon_element := Element.Kind.NONE
