extends Control

var panel_array: Array[HBoxContainer] = []

@export var current_day: int = 1

@onready var panel_container: VBoxContainer = $PanelContainer


func _ready() -> void:
	for panel in panel_container.get_children():
		panel.set_day(current_day)
		panel_array.append(panel)
