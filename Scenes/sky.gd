extends Node2D


@export var star_count=150

var stars=[]
var time=0

func _ready():
	var screen=get_viewport_rect().size
	for i in range(star_count):
		stars.append({"pos":Vector2(randf_range(0,screen.x),randf_range(0,screen.y)),"size":randf_range(0.5,2),"speeed":randf_range(1.0,3.0),"offset":randf_range(0,TAU)})
func _process(delta):
	time+=delta
	queue_redraw()
func _draw():
	for star in stars:
		var brightness=0.6+sin(time*star.speed+star.offset)*0.4
		draw_circle(star.pos,star.size,Color(1,1,1,brightness))
	draw_moon()
func draw_moon(): 
	var moon_pos=Vector2(1020,110)
	for i in range(10,0,-1):
		draw_circle(moon_pos,40+i*5,Color(1,1,0.8,0.015))
	draw_circle(moon_pos,40,Color("#FFF6CE"))
	draw_circle(moon_pos+Vector2(15,-10),35,Color("#101B3D"))
