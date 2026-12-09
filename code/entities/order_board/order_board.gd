class_name OrderBoard
extends Node3D

@export var camera_movement: CameraMovement

@onready var _label: Label3D = $OrderLabel


func _ready() -> void:
	CoffeeManager.coffee_changed.connect(_on_coffee_changed)
	call_deferred("_bind_camera")
	_update_label(CoffeeManager.coffee_needed)


func bind_camera(camera: CameraMovement) -> void:
	camera_movement = camera
	_bind_camera()


func _bind_camera() -> void:
	if camera_movement == null:
		camera_movement = get_tree().get_first_node_in_group("camera_movement") as CameraMovement
	if camera_movement == null:
		visible = true
		return
	if not camera_movement.angle_changed.is_connected(_on_camera_angle_changed):
		camera_movement.angle_changed.connect(_on_camera_angle_changed)
	_set_visible_for_angle(camera_movement.get_current_angle())


func _on_coffee_changed(new_coffee: String) -> void:
	_update_label(new_coffee)


func _on_camera_angle_changed(angle: CameraMovement.Angle) -> void:
	_set_visible_for_angle(angle)


func _set_visible_for_angle(angle: CameraMovement.Angle) -> void:
	visible = angle == CameraMovement.Angle.FRONT


func _update_label(recipe: String) -> void:
	if recipe.is_empty():
		_label.text = "ORDER\n---"
	else:
		_label.text = "ORDER\n%s" % recipe.replace("-", "\n+")
