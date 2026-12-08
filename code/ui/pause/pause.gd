class_name PauseMenu
extends Control

@onready var settings: Control = $"../../Settings/SettingsMenu"

var paused: bool = false

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("Pause"):
		if paused:
			unpause()
		else:
			pause()

func pause() -> void:
	show()
	paused = true

func unpause() -> void:
	hide()
	paused = false


func _on_button_pressed() -> void:
	unpause()


func _on_button_2_pressed() -> void:
	settings.open_settings()
