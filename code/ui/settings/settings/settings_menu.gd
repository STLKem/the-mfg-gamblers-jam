class_name SettingsMenu
extends Control

signal exit_pressed

@onready var exit_button: Button = %exitButton

func _ready():
	exit_button.pressed.connect(_on_exit_button_pressed)

func _on_exit_button_pressed():
	exit_pressed.emit()
