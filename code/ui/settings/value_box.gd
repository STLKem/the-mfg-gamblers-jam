@tool
extends HBoxContainer

@onready var label: Label = $Label
@onready var spin_box: SpinBox = $SpinBox

@export var setting_name: String
@export var min_value : int
@export var max_value : int
@export var step : int
@export var value : int
@export_tool_button("Update") var update_action = update

signal value_change(v: int)

func update() -> void:
	label.text = setting_name
	spin_box.min_value = min_value
	spin_box.max_value = max_value
	spin_box.step = step
	spin_box.value = value


func _ready() -> void:
	update()


func _on_spin_box_value_changed(v: int) -> void:
	emit_signal("value_change", v)
