extends Area2D


func _ready():
	add_to_group("heart")
	var hitbox=CollisionShape2D.new()
	hitbox.shape=CircleShape2D.new()
	hitbox.shape.radius=22
	add_child(hitbox)
func _draw():
	draw_circle(Vector2.ZERO,29,Color("#FF507544"))
	var red=Color("#FF315B")
	draw_circle(Vector2(-9,-7),12,red)
	draw_circle(Vector2(9,-7),12,red)
	draw_colored_polygon(PackedVector2Array([Vector2(-19,0),Vector2(19,0),Vector2(0,20)]),red)
	draw_rect(Rect2(-8,-4,16,5),Color.WHITE)
	draw_rect(Rect2(-2.5,-9.5,5,16),Color.WHITE)
