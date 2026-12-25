extends Area2D


@export var rotation_speed=2

func _ready():
	add_to_group("obstacle")
func _process(delta):
	rotation+=rotation_speed*delta
