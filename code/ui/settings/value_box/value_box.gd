class_name ValueBoxComponent
extends HBoxContainer

@onready var label: Label = $Label
@onready var spin_box: SpinBox = $SpinBox

@export var setting_name: String
@export var min_value : int
@export var max_value : int
@export var step : int
@export var value : int

signal value_change(v: int)

func update() -> void:
	label.text = setting_name
	spin_box.min_value = min_value
	spin_box.max_value = max_value
	spin_box.step = step
	spin_box.set_value_no_signal(value)


func _ready() -> void:
	update()


func _on_spin_box_value_changed(v: float) -> void:
	value = roundi(v)
	value_change.emit(value)
