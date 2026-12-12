extends Control

signal quota_completed

@onready var label: Label = $PanelContainer/Label

var coffees_made: int = 0
var daily_quota: int = 5
var reached: bool = false


func _ready() -> void:
	update_ui()


func set_quota(quota: int) -> void:
	daily_quota = quota
	coffees_made = 0
	reached = false
	update_ui()


func add_coffee(amount: int = 1) -> void:
	coffees_made += amount
	update_ui()
	if not reached and coffees_made >= daily_quota:
		reached = true
		quota_completed.emit()


func update_ui() -> void:
	label.text = "Quota: %d / %d" % [coffees_made, daily_quota]
	   
