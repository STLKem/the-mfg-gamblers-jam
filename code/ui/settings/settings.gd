class_name SettingsMenu
extends Control

@onready var ui: CanvasLayer = $"../../UI"

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Pause") and visible:
		close_settings()

func open_settings() -> void:
	ui.hide()
	show()

func close_settings() -> void:
	ui.show()
	hide()

func _on_button_pressed() -> void:
	close_settings()
