extends Node2D


const HOUSE=preload("res://Scenes/houses.tscn")
const GIFT=preload("res://Scenes/present.tscn")
const OBSTACLE_1=preload("res://Scenes/obstacle_1.tscn")
const SAVE_PATH="user://highscore.save"
const ICICLE=preload("res://Scenes/icicle.gd")
const HEART=preload("res://Scenes/heart.gd")
const MAX_HP=7
const STAR=preload("res://Scenes/star.gd")

@export var world_speed=200.0
@export var obstacle_interval=3.0
@export var invincibility_time=1.5
@export var max_speed=450.0
@export var min_obstacle_interval=1.0
@export var star_duration=5.0

var next_x=500
var cooldown=0
var health=5
var game_over=false
var obstacle_timer=2
var invincible=false
var distance=0.0
var starting_speed=200.0
var starting_interval=3.0
var best_distance=0
var last_was_ice=false
var heart_timer=0.1
var damage_tween:Tween
var record_beaten=false
var hp_tween:Tween
var star_timer=10
var star_time=0
var counting_down=true

func _ready():
	$UI/Damage.modulate.a=0
	load_highscore()
	$UI/HealthLabel.text="HP "+str(health)
	$UI/Best.text="BEST "+str(best_distance)+" km"
	$Player.area_entered.connect(_on_player_area_entered)
	start_countdown()
func _physics_process(delta):
	if game_over:
		if Input.is_action_just_pressed("restart"):
			get_tree().reload_current_scene()
		return
	update_difficulty(delta)
	var movement=world_speed*delta
	move_obstacles(delta)
	update_hearts(delta)
	update_stars(delta)
	update_star_power(delta)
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
			$UI/PresentHUD.highlight(color)
			SoundManager.drop()
			cooldown=0.5
			break
func lose_hp():
	if game_over:
		return
	health-=1
	update_hp_warning()
	damage_flash()
	if health>0:
		SoundManager.damage()
	$UI/HealthLabel.text="HP "+str(health)
	if health<=0:
		game_over=true
		game_over_overlay()
		SoundManager.game_over()
		if int(distance)>best_distance:
			best_distance=int(distance)
			save_highscore()
			$UI/Best.text="BEST "+str(best_distance)+" km"
			$UI/GameOver.text="NEW RECORD!\n"+str(best_distance)+" km\nR to restart"
		else:
			$UI/GameOver.text="GAME OVER\n"+str(int(distance))+" km\nR to restart"
		$UI/GameOver.show()
		$UI/PauseButton.hide()
		$Player.set_process(false)
		$House.process_mode=Node.PROCESS_MODE_DISABLED
		$Present.process_mode=Node.PROCESS_MODE_DISABLED
		$Obstacles.process_mode=Node.PROCESS_MODE_DISABLED
func spawn_obstacle():
	var screen=get_viewport_rect().size
	var x=screen.x+60
	if distance>=500 and not last_was_ice and randf()<0.2:
		var ice=ICICLE.new()
		var middle=($Player.min_height+$Player.max_height)/2
		ice.setup(randf()<0.5,middle,screen.y)
		ice.position=Vector2(x,0)
		$Obstacles.add_child(ice)
		last_was_ice=true
	else:
		var obstacle=OBSTACLE_1.instantiate()
		obstacle.position=Vector2(x,randi_range(60,370))
		$Obstacles.add_child(obstacle)
		last_was_ice=false
func move_obstacles(delta):
	obstacle_timer-=delta
	if obstacle_timer<=0:
		spawn_obstacle()
		obstacle_timer=obstacle_interval
	for obstacle in $Obstacles.get_children():
		obstacle.position.x-=world_speed*delta
		if obstacle.position.x<-60:
			obstacle.queue_free()
func _on_player_area_entered(area):
	if game_over:
		return
	if area.is_in_group("star"):
		star_time=star_duration
		SoundManager.star()
		$Player/Santa.modulate=Color.GOLD
		area.queue_free()
		return
	if area.is_in_group("obstacle") and star_time>0:
		area.queue_free()
		return
	if area.is_in_group("heart") and not game_over:
		if health<MAX_HP:
			health+=1
			SoundManager.heart()
			update_hp_warning()
			$UI/HealthLabel.text="HP "+str(health)
		area.queue_free()
		return
	if game_over or invincible:
		return
	if area.is_in_group("obstacle"):
		area.queue_free()
		invincible=true
		shake()
		lose_hp()
		if game_over:
			return
		var tween=create_tween()
		tween.set_loops(5)
		tween.tween_property($Player,"modulate:a",0.3,invincibility_time/10)
		tween.tween_property($Player,"modulate:a",1.0,invincibility_time/10)
		await tween.finished
		invincible=false
func update_difficulty(delta):
	distance+=world_speed*delta/10.0
	$UI/DistanceLabel.text=str(int(distance))+" km"
	if int(distance)>best_distance and not record_beaten:
		record_beaten=true
		SoundManager.record()
		$UI/Best.text="NEW RECORD!"
		$UI/Best.add_theme_color_override("font_color",Color.GOLD)
	var difficulty=clampf(distance/2000.0,0,1)
	world_speed=lerpf(starting_speed,max_speed,difficulty)
	obstacle_interval=lerpf(starting_interval,min_obstacle_interval,difficulty)
func save_highscore():
	$UI/GameOver.add_theme_color_override("font_color",Color.GOLD)
	var file=FileAccess.open(SAVE_PATH,FileAccess.WRITE)
	if file:
		file.store_32(best_distance)
		file.close()
func load_highscore():
	if FileAccess.file_exists(SAVE_PATH):
		var file=FileAccess.open(SAVE_PATH,FileAccess.READ)
		if file:
			best_distance=file.get_32()
			file.close()
func update_hearts(delta):
	heart_timer-=delta
	if heart_timer>0:
		return
	if obstacle_timer<0.45 or obstacle_timer>obstacle_interval-0.45:
		return
	var heart=HEART.new()
	heart.position=Vector2(get_viewport_rect().size.x+60,randi_range(100,340))
	$Obstacles.add_child(heart)
	heart_timer=randf_range(6,9)
func damage_flash():
	if damage_tween:
		damage_tween.kill()
	$UI/Damage.modulate.a=0.25
	damage_tween=create_tween()
	damage_tween.tween_property($UI/Damage,"modulate:a",0,0.35)
func update_hp_warning():
	var label=$UI/HealthLabel
	if hp_tween:
		hp_tween.kill()
	label.modulate.a=1
	if health==1:
		label.add_theme_color_override("font_color",Color.RED)
		hp_tween=create_tween()
		hp_tween.set_loops()
		hp_tween.tween_property(label,"modulate:a",0.3,0.3)
		hp_tween.tween_property(label,"modulate:a",1.0,0.3)
	else:
		label.remove_theme_color_override("font_color")
func update_stars(delta):
	star_timer-=delta
	if star_timer>0:
		return
	if obstacle_timer<0.45 or obstacle_timer>obstacle_interval-0.45:
		return
	var star=STAR.new()
	star.position=Vector2(get_viewport_rect().size.x+60,randi_range(100,340))
	$Obstacles.add_child(star)
	star_timer=randf_range(15,25)
func update_star_power(delta):
	if star_time<=0:
		return
	star_time-=delta
	if star_time<=0:
		star_time=0
		$Player/Santa.modulate=Color.WHITE
	elif star_time<1.5:
		if int(star_time*10)%2==0:
			$Player/Santa.modulate=Color.GOLD
		else:
			$Player/Santa.modulate=Color.WHITE
func game_over_overlay():
	if damage_tween:
		damage_tween.kill()
	$UI/Damage.color=Color.DARK_RED
	damage_tween=create_tween()
	damage_tween.tween_property($UI/Damage,"modulate:a",0.65,0.8)
func start_countdown():
	var label=$UI/Countdown
	counting_down=true
	get_tree().paused=true
	$UI/PauseButton.hide()
	label.show()
	label.pivot_offset=label.size/2
	for number in ["3","2","1","GO!"]:
		label.text=number
		label.scale=Vector2(1.6,1.6)
		label.modulate.a=1
		if number=="GO!":
			label.add_theme_color_override("font_color",Color.GREEN)
			counting_down=false
			get_tree().paused=false
			$UI/PauseButton.show()
		var tween=create_tween()
		tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		tween.tween_property(label,"scale",Vector2.ONE,0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.tween_interval(0.5)
		tween.tween_property(label,"modulate:a",0,0.25)
		await tween.finished
	label.hide()
func shake():
	var tween=create_tween()
	for i in range(6):
		var shake=Vector2(randf_range(-6,6),randf_range(-6,6))
		tween.tween_property(self,"position",shake,0.025)
	tween.tween_property(self,"position",Vector2.ZERO,0.05)
	
