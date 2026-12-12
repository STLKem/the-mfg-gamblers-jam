class_name SettingsMenu
extends Control

@export var back_to_game: PackedScene = preload("res://code/game_tree/game_tree.tscn")

func _ready():
	$exitButton.pressed.connect(_on_exit_button_pressed)

func _on_exit_button_pressed():
	back_to_game.instantiate()
	get_tree().change_scene_to_file("res://code/game_tree/game_tree.tscn")
	
