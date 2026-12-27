extends Area2D


var time=0

func _ready():
	add_to_group("star")
	var hitbox=CollisionShape2D.new()
	hitbox.shape=CircleShape2D.new()
	hitbox.shape.radius=24
	add_child(hitbox)
func _process(delta):
	time+=delta
	rotation+=delta*1.5
	var pulse=1+sin(time*5)*0.1
	scale=Vector2(pulse,pulse)
func _draw():
	draw_circle(Vector2.ZERO,32,Color("#FFD70025"))
	draw_circle(Vector2.ZERO,32,Color("#FFD70040"))
	var points=PackedVector2Array()
	for i in range(10):
		var angle=i*PI/5-PI/2
		var radius=24 if i%2==0 else 11
		points.append(Vector2(cos(angle)*radius,sin(angle)*radius))
	draw_colored_polygon(points,Color.YELLOW)
	draw_circle(Vector2(-4,-5),4,Color("#FFFACD"))
