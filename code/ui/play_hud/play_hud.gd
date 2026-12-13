extends Control

class_name PlayHud

const AD_HINT_SECONDS: float = 8.0

@onready var _hint_label: Label = $HintBanner/HintLabel
@onready var _hint_banner: PanelContainer = $HintBanner

var _ad_hint_elapsed: float = 0.0
var _ad_hint_done: bool = false
var _waiting_for_timeloop: bool = false


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE


func reset_session_hints() -> void:
	_ad_hint_elapsed = 0.0
	_ad_hint_done = false


func set_waiting_for_timeloop(value: bool) -> void:
	_waiting_for_timeloop = value


func _process(delta: float) -> void:
	if not visible:
		return
	if not _ad_hint_done:
		_ad_hint_elapsed += delta
		if _ad_hint_elapsed >= AD_HINT_SECONDS:
			_ad_hint_done = true
	_hint_label.text = _current_hint()
	_hint_banner.visible = not _hint_label.text.is_empty()


func _current_hint() -> String:
	if not _ad_hint_done:
		return "A / D moves the camera. The cup follows — do not drag it to the other screen."

	var camera := get_tree().get_first_node_in_group("camera_movement") as CameraMovement
	var machine := get_tree().get_first_node_in_group("coffee_machine") as CoffeeMachine
	if camera == null or machine == null:
		return ""

	var picked := camera.get_picked_item()
	if camera.get_current_angle() == CameraMovement.Angle.FRONT:
		if picked is CoffeeCup:
			return "Drop the cup on the customer to serve."
		if _waiting_for_timeloop:
			return "Press D, then pull the lever on the machine to time-loop."
		return ""

	if _waiting_for_timeloop:
		return "Pull the lever on the coffee machine to time-loop."

	if picked is IngredientItem or (picked is ShelfTopping and (picked as ShelfTopping).is_ingredient):
		return "Drop the ingredient into the top of the coffee machine."

	if machine.has_cup():
		var cup := machine.get_slotted_cup()
		if cup != null and cup.has_coffee():
			return "Drag the cup out of the machine to add toppings."
		if machine.get_loaded_ingredient_count() == 0:
			return "Add all ingredients first, then press brew."
	return ""
