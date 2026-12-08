class_name GraphicsCategory
extends VBoxContainer


func _on_check_box_value_change(v: bool) -> void:
	if v:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func _on_value_box_value_change(v: int) -> void:
	Engine.max_fps = v


func _on_check_box_2_value_change(v: bool) -> void:
	if v:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED)
	else:
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
