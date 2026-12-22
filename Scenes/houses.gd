extends Node2D


@export var red_present:Texture2D
@export var blue_present:Texture2D
@export var green_present:Texture2D

var requested_present=""
var delivered=false
var float_time=0.0

func _ready():
	var presents=["red","blue","green"]
	requested_present=presents.pick_random()
	match requested_present:
		"red":
			$Chimney/Icon.texture=red_present
		"blue":
			$Chimney/Icon.texture=blue_present
		"green":
			$Chimney/Icon.texture=green_present
func _process(delta):
	float_time+=delta
	$Chimney/Icon.position.y=-65+sin(float_time*3)*5
