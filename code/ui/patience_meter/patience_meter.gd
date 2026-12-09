extends CanvasLayer

@onready var _root: Control = $Root
@onready var _bar: ProgressBar = $Root/VBox/PatienceBar
@onready var _label: Label = $Root/VBox/Label


func _ready() -> void:
	_bar.min_value = 0.0
	_bar.max_value = 1.0
	_bar.value = 0.0
	_label.text = "Patience"
	_root.visible = false
	GlobalSignals.patience_updated.connect(_on_patience_updated)
	GlobalSignals.order_placed.connect(_on_order_placed)
	GlobalSignals.order_resolved.connect(_on_order_resolved)
	GlobalSignals.order_timed_out.connect(_on_order_timed_out)


func _on_patience_updated(ratio: float) -> void:
	_bar.value = clampf(ratio, 0.0, 1.0)
	_update_visibility()


func _on_order_placed(_recipe: String) -> void:
	_bar.value = 1.0
	_label.text = "Patience"
	_update_visibility()


func _on_order_resolved(_success: bool) -> void:
	_bar.value = 0.0
	_update_visibility()


func _on_order_timed_out() -> void:
	_bar.value = 0.0
	_update_visibility()


func _update_visibility() -> void:
	var has_order := CoffeeManager.has_active_order()
	_root.visible = has_order and _bar.value > 0.0
