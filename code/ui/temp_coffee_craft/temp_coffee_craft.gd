extends CanvasLayer

# Debug HUD: shows ordered + currently brewed recipe while testing the 3D machine.


@onready var _root: Control = $BrewRoot
@onready var _current_label: Label = $BrewRoot/Panel/VBox/CurrentLabel
@onready var _needed_label: Label = $BrewRoot/Panel/VBox/NeededLabel


func _ready() -> void:
	_root.visible = true
	CoffeeManager.current_coffee_updated.connect(_on_current_updated)
	CoffeeManager.coffee_changed.connect(_on_needed_updated)
	_refresh_labels()


func _on_current_updated(_value: String) -> void:
	_refresh_labels()


func _on_needed_updated(_value: String) -> void:
	_refresh_labels()


func _refresh_labels() -> void:
	var current := CoffeeManager.coffee_current
	var needed := CoffeeManager.coffee_needed
	_current_label.text = "Brewed: %s" % (current if not current.is_empty() else "-")
	_needed_label.text = "Ordered: %s" % (needed if not needed.is_empty() else "-")
