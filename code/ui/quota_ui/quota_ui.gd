extends Control

@onready var label: Label = $PanelContainer/Label

var coffees_made: int = 0
var daily_quota: int = 5


func _ready() -> void:
	update_ui()


func update_ui() -> void:
	label.text = "Quota: %d / %d" % [coffees_made, daily_quota]

