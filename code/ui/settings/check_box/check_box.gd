class_name CheckButtonComponent
extends HBoxContainer

@onready var label: Label = $Label
@onready var check_button: CheckButton = $CheckButton

@export var setting_name: String
@export var setting_key: StringName
@export var value : bool

signal value_change(v: bool, key: StringName)

func update() -> void:
	label.text = setting_name
	check_button.set_pressed_no_signal(value)

func _ready() -> void:
	update()


func _on_check_button_toggled(toggled_on: bool) -> void:
	value = toggled_on
	value_change.emit(toggled_on, setting_key)
