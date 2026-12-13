extends VideoStreamPlayer


func _input(event: InputEvent) -> void:
	if not is_playing():
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		stop()
		finished.emit()
