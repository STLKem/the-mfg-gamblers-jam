extends HBoxContainer

signal state_changed

var buttons_selected: int = 0:
	set(value):
		if self.buttons_selected == value:
			return
		
		var limit_reached = (value >= self.current_day)
		for button in self.button_array:
			if button.get_state() == -1:
				button.disabled = limit_reached
			else:
				button.disabled = false
		buttons_selected = value

var button_array: Array[Button] = []

@export var current_day: int = 1
@export var text: String = 'Person'

@onready var name_label: Label = $NameLabel
@onready var button_container: GridContainer = $ButtonContainer


func _ready() -> void:
	name_label.text = text
	
	for button in self.button_container.get_children():
		button.state_changed = state_changed
		self.button_array.append(button)

func get_label():
	return self.text

func set_label(value: String):
	name_label.text = value
	self.text = value

func set_day(value: int):
	if value > 0:
		self.current_day = value

func _on_state_changed() -> void:
	var have_state = 0
	for button in self.button_array:
		if button.get_state() in [0, 1]:
			have_state += 1
	self.buttons_selected = have_state
