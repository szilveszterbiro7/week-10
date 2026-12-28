extends Node2D

signal failed

@export var red_present:Texture2D
@export var blue_present:Texture2D
@export var green_present:Texture2D

var requested_present=""
var delivered=false
var float_time=0.0

func _ready():
	$Chimney.area_entered.connect(_on_chimney_area_entered)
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
func _on_chimney_area_entered(area):
	if delivered:
		return
	if area.is_in_group("present") and not area.is_queued_for_deletion():
		delivered=true
		$Chimney/Icon.hide()
		if area.present_type!=requested_present:
			failed.emit()
		else:
			delivery_particles()
			SoundManager.delivery()
		area.queue_free()
func missed_delivery():
	if delivered:
		return
	delivered=true
	$Chimney/Icon.hide()
	failed.emit()
func delivery_particles():
	var particles=CPUParticles2D.new()
	particles.emitting=false
	particles.amount=30
	particles.lifetime=1
	particles.one_shot=true
	particles.explosiveness=1
	particles.direction=Vector2(-1,0)
	particles.spread=100
	particles.gravity=Vector2(0,100)
	particles.initial_velocity_min=80
	particles.initial_velocity_max=180
	particles.scale_amount_min=3
	particles.scale_amount_max=6
	particles.color=Color("#FFD700")
	var gradient=Gradient.new()
	gradient.set_color(0,Color.WHITE)
	gradient.set_color(1,Color(1,0.7,0,0))
	particles.color_ramp=gradient
	get_tree().current_scene.add_child(particles)
	particles.global_position=$Chimney/CollisionShape2D.global_position
	particles.finished.connect(particles.queue_free)
	particles.emitting=true
