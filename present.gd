extends Area2D

signal present_missed

@export var gravit=1000
@export var red_present:Texture2D
@export var blue_present:Texture2D
@export var green_present:Texture2D

var present_type=""
var velocity_y=0

func _ready():
	add_to_group("present")
	match present_type:
		"red":
			$TextureRect.texture=red_present
		"blue":
			$TextureRect.texture=blue_present
		"green":
			$TextureRect.texture=green_present
func _physics_process(delta):
	velocity_y+=gravit*delta
	position.y+=velocity_y*delta
	if global_position.y>670:
		present_missed.emit()
		queue_free()
