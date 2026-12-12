class_name SliderComponent
extends HBoxContainer

@onready var label: Label = $Label
@onready var h_slider: HSlider = $HSlider

@export var setting_name: String
@export var min_value : int = 0
@export var max_value : int = 100
@export var step : int = 1
@export var value : int = 100

signal value_change(v: int, bus: StringName)

func update() -> void:
	label.text = setting_name
	h_slider.min_value = min_value
	h_slider.max_value = max_value
	h_slider.step = step
	h_slider.value = value

func _ready() -> void:
	update()

func _on_h_slider_drag_ended(value_changed: bool) -> void:
	if not value_changed:
		return
	var bus = StringName(setting_name.split(" ")[0])
	emit_signal("value_change", h_slider.value, bus)
