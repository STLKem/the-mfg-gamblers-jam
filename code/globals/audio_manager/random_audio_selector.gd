extends Node

class_name random_audio_selector
var children: Array


func _ready() -> void:
	if get_children().is_empty() == false:
		children = get_children()


func select_random_var() -> AudioStreamPlayer:
	var picked_var = children.pick_random()
	if picked_var is not AudioStreamPlayer:
		push_warning("%d is not AudioStreamPlayer" %picked_var)
	return children.pick_random()
