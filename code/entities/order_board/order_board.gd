class_name OrderBoard
extends Node3D

@onready var _label: Label3D = $OrderLabel


func _ready() -> void:
	CoffeeManager.coffee_changed.connect(_on_coffee_changed)
	_update_label(CoffeeManager.coffee_needed)


func _on_coffee_changed(new_coffee: String) -> void:
	print("LOGGING order_board.gd: new_coffee ", new_coffee)
	_update_label(new_coffee)


func _update_label(recipe: String) -> void:
	if recipe.is_empty():
		_label.text = "ORDER\n---"
	else:
		# Full order: hot-latte-caramel → lines for each part.
		_label.text = "ORDER\n%s" % recipe.replace("-", "\n")
