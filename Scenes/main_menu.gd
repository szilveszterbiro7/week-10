extends Node2D


const SAVE_PATH="user://highscore.save"

var world_speed=60
var game_over=false
var time=0
var best_distance=0

func _ready():
	load_highscore()
	$UI/Best.text="BEST "+str(best_distance)+" km"
	$UI/Buttons/Play.pressed.connect(play)
	$UI/Buttons/Controls.pressed.connect(show_contr)
	$UI/Buttons/Exit.pressed.connect(exit)
	$UI/Buttons/Play.grab_focus()
func _process(delta):
	time+=delta
	$Santa.position.y=280+sin(time*2)*15
	$Santa.rotation_degrees=sin(time*2)*4
func play():
	get_tree().change_scene_to_file("res://Scenes/main.tscn")
func show_contr():
	$ControlsPanel.popup_centered()
func exit():
	get_tree().quit()
func load_highscore():
	if FileAccess.file_exists(SAVE_PATH):
		var file=FileAccess.open(SAVE_PATH,FileAccess.READ)
		if file:
			best_distance=file.get_32()
			file.close()
