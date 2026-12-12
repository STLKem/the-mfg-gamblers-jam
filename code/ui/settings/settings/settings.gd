class_name SettingsMenu
extends Control

func _ready():
	$exitButton.pressed.connect(_on_exit_button_pressed)

func _on_exit_button_pressed():
	get_tree().change_scene_to_file("res://code/game_tree/game_tree.tscn")
