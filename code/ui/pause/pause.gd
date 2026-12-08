class_name PauseMenu
extends Control

signal close_pause_menu()
signal open_settings_menu()

func _on_button_pressed() -> void:
	emit_signal("close_pause_menu")


func _on_button_2_pressed() -> void:
	emit_signal("open_settings_menu")
