extends InteractableComponent

class_name InteractableButtonComponent

signal button_pressed(button_number:int)

var numbers: Array = []

func _ready() -> void:
	self.add_to_group("coffee_machine_buttons")

func interact() -> void:
	var button_number: int
	if get_parent() != null and get_parent().name.begins_with("Button_"):
		button_number = int(get_parent().name.get_slice("_",1))
		
	self.button_pressed.emit(button_number)
