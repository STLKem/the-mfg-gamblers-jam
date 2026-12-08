class_name SettingsMenu
extends Control

signal close_settings_menu()


func _on_button_pressed() -> void:
	emit_signal("close_settings_menu")
