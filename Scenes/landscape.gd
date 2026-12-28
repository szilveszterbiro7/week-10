extends Node2D

const REDRAW_INTERVAL=1.0/40.0

var scroll=0
var redraw_timer=0.0

func _process(delta):
	if get_parent().game_over:
		return
	scroll+=get_parent().world_speed*delta
	redraw_timer+=delta
	if redraw_timer>=REDRAW_INTERVAL:
		redraw_timer=fmod(redraw_timer,REDRAW_INTERVAL)
		queue_redraw()
func _draw():
	draw_gradient()
	draw_mountains()
	draw_lights()
	draw_forest(0.25,550,35,Color("2f4c96ff"))
	draw_forest(0.5,610,75,Color("132853ff"))
func draw_gradient():
	var width=get_viewport_rect().size.x
	for i in range(30):
		var color=Color("6d8dd8ff")
		color.a=float(i)/40
		draw_rect(Rect2(0,200+i*10,width,10),color)
func draw_mountains():
	var heights=[160,100,130,90,175,115,140,100]
	var offset=int(scroll*0.1)%1440
	for i in range(-2,17):
		var x=i*180-offset
		var height=heights[posmod(i,heights.size())]
		draw_mountain(x,500,height)
	draw_rect(Rect2(0,500,get_viewport_rect().size.x,300),Color("#263D73"))
func draw_mountain(x,y,height):
	for i in range(0,height,8):
		var width=i*1.35
		var pos_y=y-height+i
		var left=Color("6282c3ff")
		var right=Color("355195ff")
		if i<height*0.25:
			left=Color("ffffffff")
			right=Color("25395bff")
		var ridge=sin(i*0.08)*8
		draw_rect(Rect2(x-width,pos_y,width+ridge,8),left)
		draw_rect(Rect2(x+ridge,pos_y,width-ridge,8),right)
func draw_lights():
	var offset=int(scroll*0.15)%400
	for i in range(-1,5):
		for k in range(12):
			var x=i*400+k*9-offset
			var y=465+sin(k*3.7)*8
			draw_rect(Rect2(x,y,4,4),Color("f2cb92ff"))
func draw_forest(speed,y,spacing,color):
	var width=get_viewport_rect().size.x
	var offset=int(scroll*speed)%(spacing*10)
	draw_rect(Rect2(0,y,width,300),color)
	for i in range(-1,int(width/spacing)+12):
		var x=i*spacing-offset
		var height=80+sin(posmod(i,10)*4.5)*25
		if spacing==75:
			height+=35
		draw_tree(x,y,height,color,spacing==75)
func draw_tree(x,y,height,color,snowy):
	for layer in range(3):
		var top=y-height+layer*height*0.25
		var layer_height=height*0.5
		for k in range(0,int(layer_height),8):
			var size=4+k*0.55
			var tree_color=color
			if snowy and k<12:
				tree_color=Color("ffffffff")
			draw_rect(Rect2(x-size,top+k,size*2,8),tree_color)
