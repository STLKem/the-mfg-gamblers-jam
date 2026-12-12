class_name CheckButtonComponent
extends HBoxContainer

@onready var label: Label = $Label
@onready var check_button: CheckButton = $CheckButton

@export var setting_name: String
@export var value : bool

signal value_change(v: bool)

func update() -> void:
	label.text = setting_name
	check_button.button_pressed = value

func _ready() -> void:
	update()


func _on_check_button_toggled(toggled_on: bool) -> void:
	emit_signal("value_change", toggled_on)
