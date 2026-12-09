class_name SettingsMenu
extends Control

signal exit_settings_button_pressed()


func _on_button_pressed() -> void:
	emit_signal("exit_settings_button_pressed")
