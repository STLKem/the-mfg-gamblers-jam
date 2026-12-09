class_name PauseMenu
extends Control

signal resume_button_pressed()
signal open_settings_button_pressed()
signal quit_game_button_pressed()

func _on_button_pressed() -> void:
	emit_signal("resume_button_pressed")


func _on_button_2_pressed() -> void:
	emit_signal("open_settings_button_pressed")


func _on_button_3_pressed() -> void:
	emit_signal("quit_game_button_pressed")
