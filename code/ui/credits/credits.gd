extends Control

class_name CreditsMenu

signal exit_pressed

func _ready():
	$exitButton.pressed.connect(_on_exit_button_pressed)

func _on_exit_button_pressed():
	exit_pressed.emit()
