extends InteractableComponent

class_name InteractableButtonComponent

signal button_pressed(button_number: int)

@export var button_number: int


func _ready() -> void:
	add_to_group(GlobalConstants.COFFEE_BUTTONS_GROUP)


func interact() -> void:
	button_pressed.emit(button_number)
