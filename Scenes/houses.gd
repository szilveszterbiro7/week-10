extends Node2D

signal failed

@export var red_present:Texture2D
@export var blue_present:Texture2D
@export var green_present:Texture2D

var requested_present=""
var delivered=false
var float_time=0.0

func _ready():
	$Chimney.area_entered.connect(_on_chimney_area_entered)
	var presents=["red","blue","green"]
	requested_present=presents.pick_random()
	match requested_present:
		"red":
			$Chimney/Icon.texture=red_present
		"blue":
			$Chimney/Icon.texture=blue_present
		"green":
			$Chimney/Icon.texture=green_present
func _process(delta):
	float_time+=delta
	$Chimney/Icon.position.y=-65+sin(float_time*3)*5
func _on_chimney_area_entered(area):
	if delivered:
		return
	if area.is_in_group("present") and not area.is_queued_for_deletion():
		delivered=true
		$Chimney/Icon.hide()
		if area.present_type!=requested_present:
			failed.emit()
		area.queue_free()
func missed_delivery():
	if delivered:
		return
	delivered=true
	$Chimney/Icon.hide()
	failed.emit()
