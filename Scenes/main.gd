extends Node2D


const HOUSE=preload("res://Scenes/houses.tscn")
const GIFT=preload("res://Scenes/present.tscn")

@export var world_speed=200

var next_x=500
var cooldown=0

func _physics_process(delta):
	var movement=world_speed*delta
	next_x-=movement
	for house in $House.get_children():
		house.position.x-=movement
		if house.position.x<-160:
			house.queue_free()
	while next_x<get_viewport_rect().size.x+150:
		var house=HOUSE.instantiate()
		house.position=Vector2(next_x,501)
		$House.add_child(house)
		next_x+=randi_range(300,500)
	cooldown-=delta
	if cooldown>0:
		return
	for color in ["red","green","blue"]:
		if Input.is_action_just_pressed("drop_"+color):
			var gift=GIFT.instantiate()
			gift.present_type=color
			$Present.add_child(gift)
