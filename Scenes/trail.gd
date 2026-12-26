extends Node2D


var particles=[]
var timer=0

@export var spawn_interval=0.025

var colors=[Color("#FFD700"),Color("#FFF4A3"),Color("#FFB25E"),Color.WHITE]

func _process(delta):
	if get_parent().game_over:
		return
	timer-=delta
	if timer<=0:
		spawn_particle()
		timer=spawn_interval
	for i in range(particles.size()-1,-1,-1):
		var p=particles[i]
		p.pos.x-=get_parent().world_speed*delta
		p.pos.y+=p.drift*delta
		p.life-=delta
		if p.life<=0:
			particles.remove_at(i)
	queue_redraw()
func spawn_particle():
	var santa=$"../Player/Santa"
	var start_pos=to_local(santa.to_global(Vector2(-245,215)))
	start_pos.y+=randf_range(-6,6)
	particles.append({"pos":start_pos,"size":randf_range(2,5),"life":randf_range(0.25,0.55),"drift":randf_range(-25,25),"color":colors.pick_random()})
func _draw():
	for p in particles:
		var color=p.color
		color.a=clampf(p.life*2,0,1)
		var size=p.size*color.a
		draw_rect(Rect2(p.pos-Vector2(size,1),Vector2(size*2,2)),color)
		draw_rect(Rect2(p.pos-Vector2(1,size),Vector2(2,size*2)),color)
