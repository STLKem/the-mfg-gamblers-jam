extends CanvasLayer

# Temp brew UI on machine angle. Give button on counter angle.

var _bases: Array[String] = [
	"espresso",
	"latte",
	"cappuccino",
	"americano",
	"mocha",
]

var _toppings: Array[String] = [
	"caramel",
	"chocolate",
	"vanilla",
	"cinnamon",
]

@onready var _brew_root: Control = $BrewRoot
@onready var _give_root: Control = $GiveRoot
@onready var _current_label: Label = $BrewRoot/Panel/VBox/CurrentLabel
@onready var _base_row: HBoxContainer = $BrewRoot/Panel/VBox/BaseRow
@onready var _topping_row: HBoxContainer = $BrewRoot/Panel/VBox/ToppingRow
@onready var _give_button: Button = $GiveRoot/GiveButton


func _ready() -> void:
	_build_base_buttons()
	_build_topping_buttons()
	_give_button.pressed.connect(_on_give_pressed)
	$BrewRoot/Panel/VBox/ClearButton.pressed.connect(_on_clear_pressed)
	CoffeeManager.current_coffee_updated.connect(_on_current_updated)
	CoffeeManager.coffee_changed.connect(_on_needed_updated)
	_refresh_labels()
	call_deferred("_bind_camera")


func _bind_camera() -> void:
	var camera := get_tree().get_first_node_in_group("camera_movement") as CameraMovement
	if camera == null:
		_brew_root.visible = false
		_give_root.visible = false
		return
	camera.angle_changed.connect(_on_camera_angle_changed)
	_on_camera_angle_changed(camera.get_current_angle())


func _on_camera_angle_changed(angle: CameraMovement.Angle) -> void:
	_brew_root.visible = angle == CameraMovement.Angle.MACHINE
	_give_root.visible = angle == CameraMovement.Angle.FRONT


func _build_base_buttons() -> void:
	for base_name in _bases:
		var button := Button.new()
		button.text = base_name
		button.pressed.connect(_on_base_pressed.bind(base_name))
		_base_row.add_child(button)


func _build_topping_buttons() -> void:
	for topping_name in _toppings:
		var button := Button.new()
		button.text = topping_name
		button.pressed.connect(_on_topping_pressed.bind(topping_name))
		_topping_row.add_child(button)


func _on_base_pressed(base_name: String) -> void:
	CoffeeManager.add_coffee(base_name)


func _on_topping_pressed(topping_name: String) -> void:
	CoffeeManager.add_topping(topping_name)


func _on_clear_pressed() -> void:
	CoffeeManager.clear_coffee_current()


func _on_give_pressed() -> void:
	var npc := _find_active_npc()
	if npc == null:
		return
	npc.try_serve_current_coffee()


func _on_current_updated(_value: String) -> void:
	_refresh_labels()


func _on_needed_updated(_value: String) -> void:
	_refresh_labels()


func _refresh_labels() -> void:
	var current := CoffeeManager.coffee_current
	_current_label.text = "Brewed: %s" % (current if not current.is_empty() else "-")
	_give_button.disabled = current.is_empty() or CoffeeManager.coffee_needed.is_empty()


func _find_active_npc() -> TrialNpc:
	for node in get_tree().get_nodes_in_group("trial_npc"):
		if node is TrialNpc and is_instance_valid(node) and not node.is_queued_for_deletion():
			return node as TrialNpc
	return null
