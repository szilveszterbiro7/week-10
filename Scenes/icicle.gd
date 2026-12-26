extends Area2D


var points=PackedVector2Array()

func setup(from_top,tip_y,screen_height):
	add_to_group("obstacle")
	var base=0.0 if from_top else screen_height
	points=PackedVector2Array([Vector2(-42,base),Vector2(42,base),Vector2(0,tip_y)])
	var hitbox=CollisionPolygon2D.new()
	hitbox.polygon=points
	add_child(hitbox)
func _draw():
	draw_colored_polygon(points,Color("#77D8FF"))
	var middle=points[0].lerp(points[1],0.6)
	draw_colored_polygon(PackedVector2Array([points[0],middle,points[2]]),Color("#D9F9FF"))
	draw_line(middle,points[2],Color.WHITE,2)
