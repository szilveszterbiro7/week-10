extends Node


func _ready():
	process_mode=Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(_on_node_added)
func click():
	$Click.play()
func drop():
	$Drop.play()
func delivery():
	$Delivery.play()
func damage():
	$Damage.play()
func heart():
	$Heart.play()
func star():
	$Star.play()
func record():
	$Record.play()
func game_over():
	$GameOver.play()
func _on_node_added(node):
	if node is Button:
		node.pressed.connect(click)
