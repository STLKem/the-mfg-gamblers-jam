class_name SettingsMenu
extends Control

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Pause") and visible:
		close_settings()

func open_settings() -> void:
	for i in get_parent().get_children():
		i.hide()
	show()

func close_settings() -> void:
	for i in get_parent().get_children():
		i.show()
	hide()

func _on_button_pressed() -> void:
	close_settings()
