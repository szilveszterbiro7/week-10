extends Node2D


const HOUSE=preload("res://Scenes/houses.tscn")
const GIFT=preload("res://Scenes/present.tscn")

@export var world_speed=200

var next_x=500
var cooldown=0
var health=5
var game_over=false

func _ready():
	$UI/HealthLabel.text="HP "+str(health)
func _physics_process(delta):
	if game_over:
		if Input.is_action_just_pressed("restart"):
			get_tree().reload_current_scene()
		return
	var movement=world_speed*delta
	next_x-=movement
	for house in $House.get_children():
		house.position.x-=movement
		var chimney=house.get_node("Chimney/CollisionShape2D")
		if chimney.global_position.x<$Player.global_position.x-40:
			house.missed_delivery()
			if house.position.x<-160:
				house.queue_free()
	while next_x<get_viewport_rect().size.x+150:
		var house=HOUSE.instantiate()
		house.position=Vector2(next_x,501)
		$House.add_child(house)
		house.failed.connect(lose_hp)
		next_x+=randi_range(300,500)
	cooldown-=delta
	if cooldown>0:
		return
	for color in ["red","green","blue"]:
		if Input.is_action_just_pressed("drop_"+color):
			var gift=GIFT.instantiate()
			gift.present_type=color
			$Present.add_child(gift)
			gift.present_missed.connect(lose_hp)
			gift.global_position=$Player.global_position+Vector2(0,45)
			cooldown=0.5
			break
func lose_hp():
	if game_over:
		return
	health-=1
	$UI/HealthLabel.text="HP "+str(health)
	if health<=0:
		game_over=true
		$UI/GameOver.show()
		$Player.set_process(false)
		$House.process_mode=Node.PROCESS_MODE_DISABLED
		$Present.process_mode=Node.PROCESS_MODE_DISABLED
