extends VideoStreamPlayer


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("skip_dialogue"):
		stop()
		finished.emit()
