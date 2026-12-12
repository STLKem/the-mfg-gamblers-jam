class_name PauseMenu
extends Control

signal resume_button_pressed()
signal open_settings_button_pressed()
signal quit_game_button_pressed()

func _ready() -> void:
	$VBoxContainer/resume.pressed.connect(_on_resume_pressed)
	$VBoxContainer/settings.pressed.connect(_on_settings_pressed)
	$VBoxContainer/quit.pressed.connect(_on_quit_pressed)

func _on_resume_pressed() -> void:
	resume_button_pressed.emit()


func _on_settings_pressed() -> void:
	open_settings_button_pressed.emit()


func _on_quit_pressed() -> void:
	quit_game_button_pressed.emit()
