extends Control

class_name MarkDownBook

signal selction_confirmed

var panel_array: Array[HBoxContainer] = []

@export var current_day: int = 1:
	set(value):
		for panel in self.panel_array:
			panel.set_day(value)
		current_day = value

@onready var panel_container: VBoxContainer = $VBoxContainer/PanelContainer

func _ready() -> void:
	GlobalSignals.update_markdown_book.connect(update_markdown_book)
	for panel in self.panel_container.get_children():
		panel.set_day(self.current_day)
		self.panel_array.append(panel)

## sets the given value > 0 as current day for each panel
func set_day(value: int) -> void:
	if value > 0:
		self.current_day = value

## sets given array of size 4 as labels for each panel.
## index 0 is the top panel
func set_labels(values: Array[String], time_period: GlobalConstants.TimePeriod) -> void:
	if len(values) != len(self.panel_array):
		return
	
	for i in range(len(self.panel_array)):
		self.panel_array.get(i).set_label(values.get(i), time_period)
		self.panel_array.get(i).upd_clue(time_period)

## sets given array of size 4 as labels for every panel's button rows
func set_button_labels(values: Array[String]) -> void:
	for panel in self.panel_array:
		panel.set_button_labels(values)

## resets all states for each button on each label to be unselected
func reset_states() -> void:
	for panel in self.panel_array:
		panel.reset_states()

func is_completed() -> bool:
	return false

## compares the given key to the answers that are currently selected.
## index 0 is the top panel
func compare_to_key(key: Array[Array]) -> bool:
	if len(key) != len(self.panel_array):
		return false
	
	for i in range(len(self.panel_array)):
		if not self.panel_array.get(i).compare_to_key(key.get(i)):
			return false
	return true

# shit idea, must have made it as export variable for time_period to set it in editor
func update_markdown_book(time_period: GlobalConstants.TimePeriod) -> void:
	var names: Array[String] = GlobalConstants.NPC_NAMES_SIXTY_S if time_period == GlobalConstants.TimePeriod.SIXTY_S else GlobalConstants.NPC_NAMES_FUTURE
	var lables: Array[String] = GlobalConstants.NPC_FEATURES_SIXTY_S if time_period == GlobalConstants.TimePeriod.SIXTY_S else GlobalConstants.NPC_FEATURES_FUTURE 
	set_labels(names, time_period)
	set_button_labels(lables)

func _on_confirm_button_pressed() -> void:
	self.selction_confirmed.emit()
