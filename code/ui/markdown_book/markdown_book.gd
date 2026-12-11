extends Control

signal selction_confirmed

var panel_array: Array[HBoxContainer] = []

@export var current_day: int = 1:
	set(value):
		for panel in self.panel_array:
			panel.set_day(value)
		current_day = value

@onready var panel_container: VBoxContainer = $VBoxContainer/PanelContainer

func _ready() -> void:
	for panel in self.panel_container.get_children():
		panel.set_day(self.current_day)
		self.panel_array.append(panel)

## sets the given value > 0 as current day for each panel
func set_day(value: int) -> void:
	if value > 0:
		self.current_day = value

## sets given array of size 4 as labels for each panel.
## index 0 is the top panel
func set_labels(values: Array[String]) -> void:
	if len(values) != len(self.panel_array):
		return
	
	for i in range(len(self.panel_array)):
		self.panel_array.get(i).set_label(values.get(i))

## sets given array of size 4 as labels for each button on each panel.
## index 0 is the top panel
func set_button_labels(values: Array[Array]) -> void:
	if len(values) != len(self.panel_array):
		return
	
	for i in range(len(self.panel_array)):
		self.panel_array.get(i).set_button_labels(values.get(i))

## resets all states for each button on each label to be unselected
func reset_states() -> void:
	for panel in self.panel_array:
		panel.reset_states()

## compares the given key to the answers that are currently selected.
## index 0 is the top panel
func compare_to_key(key: Array[Array]) -> bool:
	if len(key) != len(self.panel_array):
		return false
	
	for i in range(len(self.panel_array)):
		if not self.panel_array.get(i).compare_to_key(key.get(i)):
			return false
	return true

func _on_confirm_button_pressed() -> void:
	self.selction_confirmed.emit()
