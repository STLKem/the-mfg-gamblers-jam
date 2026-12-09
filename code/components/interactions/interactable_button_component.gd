extends InteractableComponent

class_name InteractableButtonComponent

signal button_pressed(button_number:int)

@export var button_number: int
var numbers: Array = []

func _ready() -> void:
	self.add_to_group("coffee_machine_buttons")

func interact() -> void:
	self.button_pressed.emit(button_number)
