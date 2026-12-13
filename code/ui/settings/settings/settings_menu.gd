class_name SettingsMenu
extends Control

signal exit_pressed

@onready var exit_button: Button = %exitButton
@onready var reset_button: Button = %resetButton
@onready var categories_expand: CategoriesExpand = $HBoxContainer/CategoriesExpand


func _ready() -> void:
	exit_button.pressed.connect(_on_exit_button_pressed)
	reset_button.pressed.connect(_on_reset_button_pressed)
	SettingsManager.settings_reset.connect(_refresh_categories)


func _on_exit_button_pressed() -> void:
	exit_pressed.emit()


func _on_reset_button_pressed() -> void:
	SettingsManager.reset_to_defaults()


func _refresh_categories() -> void:
	for category in categories_expand.get_children():
		if category.has_method("refresh_settings"):
			category.refresh_settings()
