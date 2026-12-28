extends AudioStreamPlayer


func _ready():
	finished.connect(play_again)
func play_again():
	play()
