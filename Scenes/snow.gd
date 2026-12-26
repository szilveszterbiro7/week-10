extends Node2D


@export var snow_count=180
@export var min_speed=40.0
@export var max_speed=120.0

var snowflakes=[]
var time=0

func _ready():
	var screen=get_viewport_rect().size
	for i in range(snow_count):
		snowflakes.append({"pos":Vector2(randf_range(0,screen.x),randf_range(0,screen.y)),"size":randf_range(1,3),"speed":randf_range(min_speed,max_speed),"offset":randf_range(0,TAU),"opacity":randf_range(0.3,0.9)})
func _process(delta):
	time+=delta
	var screen=get_viewport_rect().size
	var wind=get_parent().world_speed*0.4
	for snow in snowflakes:
		snow.pos.y+=snow.speed*delta
		snow.pos.x-=wind*delta
		snow.pos.x+=sin(time*2+snow.offset)*20*delta
		if snow.pos.y>screen.y+5:
			snow.pos.y=-5
			snow.pos.x=randf_range(0,screen.x)
		if snow.pos.x<-5:
			snow.pos.x=screen.x+5
	queue_redraw()
func _draw():
	for snow in snowflakes:
		draw_circle(snow.pos,snow.size,Color(1,1,1,snow.opacity))
