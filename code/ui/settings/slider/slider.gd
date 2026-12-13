class_name SliderComponent
extends HBoxContainer

@onready var label: Label = $Label
@onready var h_slider: HSlider = $HSlider

@export var setting_name: String
@export var setting_key: StringName
@export var min_value: float = 0.0
@export var max_value: float = 100.0
@export var step: float = 1.0
@export var value: float = 100.0

signal value_change(v: float, key: StringName)

func update() -> void:
	label.text = setting_name
	h_slider.min_value = min_value
	h_slider.max_value = max_value
	h_slider.step = step
	h_slider.set_value_no_signal(clampf(value, min_value, max_value))

func _ready() -> void:
	update()
	h_slider.value_changed.connect(_on_h_slider_value_changed)

func _on_h_slider_value_changed(new_value: float) -> void:
	value = new_value
	value_change.emit(new_value, setting_key)
