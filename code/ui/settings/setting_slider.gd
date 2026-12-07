@tool
extends HBoxContainer

@onready var label: Label = $Label
@onready var h_slider: HSlider = $HSlider

@export var setting_name: String
@export var min_value : int
@export var max_value : int
@export var step : int
@export var value : int
@export_tool_button("Update") var update_action = update

signal value_change(v: int)

func update() -> void:
	label.text = setting_name
	h_slider.min_value = min_value
	h_slider.max_value = max_value
	h_slider.step = step
	h_slider.value = value

func _ready() -> void:
	update()

func _on_h_slider_drag_ended(value_changed: bool) -> void:
	emit_signal("value_change", h_slider.value)
