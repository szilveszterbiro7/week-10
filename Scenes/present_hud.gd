extends HBoxContainer


var textures=[preload("res://Assets/present1.png"),preload("res://Assets/present2.png"),preload("res://Assets/present3.png")]
var colors=["red","blue","green"]
var slots={}

func _ready():
	for i in range(3):
		create_slot(i)
func create_slot(i):
	var panel=Panel.new()
	panel.custom_minimum_size=Vector2(74,64)
	add_child(panel)
	var style=StyleBoxFlat.new()
	style.bg_color=Color("#101B3DE6")
	style.border_color=Color("#899BC9")
	style.set_border_width_all(2)
	style.set_corner_radius_all(10)
	style.shadow_color=Color(0,0,0,0.4)
	style.shadow_size=4
	panel.add_theme_stylebox_override("panel",style)
	var icon=TextureRect.new()
	icon.texture=textures[i]
	icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.size=Vector2(40,40)
	icon.position=Vector2(25,12)
	panel.add_child(icon)
	var number=Label.new()
	number.text=str(i+1)
	number.position=Vector2(8,15)
	number.add_theme_font_size_override("font_size",22)
	number.add_theme_color_override("font_color",Color.WHITE)
	panel.add_child(number)
	panel.pivot_offset=Vector2(37,32)
	slots[colors[i]]=panel
func highlight(color):
	var panel=slots[color]
	var style=panel.get_theme_stylebox("panel")
	style.border_color=Color.GOLD
	style.bg_color=Color("#354778")
	var tween=create_tween()
	tween.tween_property(panel,"scale",Vector2.ONE,0.15)
	await tween.finished
	style.border_color=Color("#899BC9")
	style.bg_color=Color("#101B3DE6")
