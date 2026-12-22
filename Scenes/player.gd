extends Area2D


@export var speed=350
@export var acceleration=1500
@export var friction=1800
@export var min_height=60
@export var max_height=370

var velocity_y=0.0

func _process(delta):
	var direction=Input.get_axis("up","down")
	if direction!=0:
		velocity_y=move_toward(velocity_y,direction*speed,acceleration*delta)
	else:
		velocity_y=move_toward(velocity_y,0,friction*delta)
	position.y+=velocity_y*delta
	position.y=clamp(position.y,min_height,max_height)
	rotation_degrees=lerp(rotation_degrees,velocity_y*0.04,8*delta)
