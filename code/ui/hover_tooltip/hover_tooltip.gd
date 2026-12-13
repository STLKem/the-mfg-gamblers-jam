extends CanvasLayer

class_name HoverTooltip

@onready var _label: Label = $Label

var _enabled: bool = false


func set_enabled(value: bool) -> void:
	_enabled = value
	if not value:
		_label.hide()


func _ready() -> void:
	_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_label.hide()


func _process(_delta: float) -> void:
	if not _enabled:
		_label.hide()
		return
	var text := _resolve_text()
	if text.is_empty():
		_label.hide()
		return
	_label.text = text
	_label.show()
	var mouse := get_viewport().get_mouse_position()
	_label.global_position = mouse + Vector2(50.0, 9.0)


func _resolve_text() -> String:
	var camera := get_tree().get_first_node_in_group("camera_movement") as CameraMovement
	if camera != null and camera.get_picked_item() != null:
		return ""

	var hovered := get_viewport().gui_get_hovered_control()
	if hovered != null:
		var ui_text := _control_label(hovered)
		if not ui_text.is_empty():
			return ui_text

	if camera == null:
		return ""
	return _label_for(camera.get_hover_object())


func _control_label(control: Control) -> String:
	var node: Node = control
	while node != null:
		if node.has_meta("hover_label"):
			return String(node.get_meta("hover_label"))
		if node is Control:
			var tip := (node as Control).tooltip_text
			if not tip.is_empty():
				return tip
		node = node.get_parent()
	return ""


func _label_for(target: Object) -> String:
	if target == null:
		return ""
	if target is IngredientItem:
		return _pretty((target as IngredientItem).ingredient_id)
	if target is ShelfTopping:
		return _pretty(String((target as ShelfTopping).id))
	if target is DragableTopping:
		return _pretty(String((target as DragableTopping).id))
	if target is ToppingTray:
		return _pretty((target as ToppingTray).get_topping_key())
	if target is CoffeeCup:
		var cup := target as CoffeeCup
		if cup.has_coffee():
			return "Coffee"
		return "Cup"
	if target is InteractableButtonComponent:
		return (target as InteractableButtonComponent).get_display_name()
	if target is InteractableComponent:
		return "Button"
	if target is Node and (target as Node).has_meta("hover_label"):
		return String((target as Node).get_meta("hover_label"))
	return ""


func _pretty(raw: String) -> String:
	if raw.is_empty():
		return ""
	return raw.replace("_", " ").capitalize()
