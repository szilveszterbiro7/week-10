extends CanvasLayer


func _ready():
	hide()
	$Buttons/Resume.pressed.connect(resume)
	$Buttons/Restart.pressed.connect(restart)
	$Buttons/Menu.pressed.connect(menu)
	$"../UI/PauseButton".pressed.connect(pause)
func _input(event):
	if get_parent().game_over or get_parent().counting_down:
		return
	if event.is_action_pressed("pause"):
		if get_tree().paused:
			resume()
		else:
			pause()
		get_viewport().set_input_as_handled()
func pause():
	if get_parent().game_over or get_parent().counting_down:
		return
	get_tree().paused=true
	show()
	$Buttons/Resume.grab_focus()
func resume():
	get_tree().paused=false
	hide()
func restart():
	get_tree().paused=false
	get_tree().reload_current_scene()
func menu():
	get_tree().paused=false
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
