class_name CameraMovement
extends Node3D

## Fired when we start moving to a new angle.
signal angle_changed(angle: Angle)

enum Angle {
	FRONT,
	MACHINE,
}

@export_group("camera movement")
@export var front_marker: Marker3D
@export var machine_marker: Marker3D
@export var switch_duration: float = 0.5
@export var enable_side_click_switch: bool = true
@export_range(0.01, 0.45, 0.01) var side_click_zone_ratio: float = 0.15
@export_range(0.01, 0.4, 0.01) var edge_margin: float = 0.12
@export var peek_yaw_degrees: float = 3.0
@export var peek_pitch_degrees: float = 2.0
@export_group("camera grabbing")
@export var max_distance: float = 100.0
## How high above its original position the item is lifted while dragged.
@export var lift_height: float = 1.5
## Higher = snappier, lower = floatier.
@export var follow_speed: float = 20.0

@onready var _camera: Camera3D = $Camera3D
@onready var _ray: RayCast3D = $RayCast3D

var _current_angle: Angle = Angle.FRONT
var _switch_tween: Tween
var _is_dialogue_active: bool = false

# this is for picked items management
var _picked_item: PickableItem = null
var _drag_height: float = 0.0


func _ready() -> void:
	add_to_group("camera_movement")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if DialogueManager != null:
		DialogueManager.dialogue_started.connect(_on_dialogue_started)
		DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	if front_marker != null:
		snap_to_angle(Angle.FRONT)


func _process(_delta: float) -> void:
	_apply_peek()

func _physics_process(delta: float) -> void:
	if _picked_item == null:
		return
	
	var point: Variant = _get_mouse_point_on_plane(_drag_height)
	if point is Vector3:
		var target: Vector3 = point
		_picked_item.global_position = _picked_item.global_position.lerp(
			target, clampf(follow_speed * delta, 0.0, 1.0)
		)



func _unhandled_input(event: InputEvent) -> void:
	if _is_dialogue_active:
		return
	
	if event.is_action_pressed("grab_item"):
		_handle_grab_item()
	elif event.is_action_pressed("ungrab_item"):
		_handle_ungrab_item()

	
	if event.is_action_pressed("camera_angle_left"):
		set_angle(Angle.FRONT)
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("camera_angle_right"):
		set_angle(Angle.MACHINE)
		get_viewport().set_input_as_handled()
		return

	if not enable_side_click_switch:
		return

	if event is InputEventMouseButton:
		var mouse_button := event as InputEventMouseButton
		if mouse_button.pressed and mouse_button.button_index == MOUSE_BUTTON_LEFT:
			var side: int = _get_side_click_zone(mouse_button.position)
			if side == Angle.FRONT:
				set_angle(Angle.FRONT)
				get_viewport().set_input_as_handled()
			elif side == Angle.MACHINE:
				set_angle(Angle.MACHINE)
				get_viewport().set_input_as_handled()


## Smoothly moves the camera to another angle.
func set_angle(angle: Angle) -> void:
	if _is_dialogue_active:
		return
	if angle == _current_angle:
		return

	var target_marker := _get_marker(angle)
	if target_marker == null:
		##TODO: add warning ? maybe
		return

	_current_angle = angle
	angle_changed.emit(angle)

	if _switch_tween != null and _switch_tween.is_running():
		_switch_tween.kill()

	_switch_tween = create_tween()
	_switch_tween.set_trans(Tween.TRANS_CUBIC)
	_switch_tween.set_ease(Tween.EASE_IN_OUT)
	_switch_tween.tween_property(self, "global_transform", target_marker.global_transform, switch_duration)


## Jump straight to an angle with no animation.
func snap_to_angle(angle: Angle) -> void:
	var target_marker := _get_marker(angle)
	if target_marker == null:
		##TODO: add warning ? maybe
		return
	if _switch_tween != null and _switch_tween.is_running():
		_switch_tween.kill()
	_current_angle = angle
	global_transform = target_marker.global_transform
	_camera.make_current()


# Same as set_angle, but works even during dialogue (used on timeout).
func force_set_angle(angle: Angle) -> void:
	if angle == _current_angle:
		return

	var target_marker := _get_marker(angle)
	if target_marker == null:
		return

	_current_angle = angle
	angle_changed.emit(angle)

	if _switch_tween != null and _switch_tween.is_running():
		_switch_tween.kill()

	_switch_tween = create_tween()
	_switch_tween.set_trans(Tween.TRANS_CUBIC)
	_switch_tween.set_ease(Tween.EASE_IN_OUT)
	_switch_tween.tween_property(self, "global_transform", target_marker.global_transform, switch_duration)


func get_current_angle() -> Angle:
	return _current_angle


func _get_marker(angle: Angle) -> Marker3D:
	match angle:
		Angle.FRONT:
			return front_marker
		Angle.MACHINE:
			return machine_marker
	return null


func _apply_peek() -> void:
	if _camera == null:
		return

	var viewport := get_viewport()
	if viewport == null:
		return

	var size := viewport.get_visible_rect().size
	if size.x <= 0.0 or size.y <= 0.0:
		_camera.rotation = Vector3.ZERO
		return

	var mouse := viewport.get_mouse_position()
	var normalized := Vector2(
		clampf(mouse.x / size.x, 0.0, 1.0),
		clampf(mouse.y / size.y, 0.0, 1.0)
	)

	var yaw_amount := _edge_amount(normalized.x)
	var pitch_amount := _edge_amount(normalized.y)

	_camera.rotation_degrees = Vector3(
		-pitch_amount * peek_pitch_degrees,
		-yaw_amount * peek_yaw_degrees,
		0.0
	)


func _edge_amount(normalized_axis: float) -> float:
	if normalized_axis < edge_margin:
		return - (1.0 - normalized_axis / edge_margin)
	if normalized_axis > 1.0 - edge_margin:
		return (normalized_axis - (1.0 - edge_margin)) / edge_margin
	return 0.0


# Returns Angle.FRONT/Angle.MACHINE, or -1 if the click is not on a side.
func _get_side_click_zone(mouse_position: Vector2) -> int:
	var size := get_viewport().get_visible_rect().size
	if size.x <= 0.0:
		return -1
	var ratio := mouse_position.x / size.x
	if ratio <= side_click_zone_ratio:
		return Angle.FRONT
	if ratio >= 1.0 - side_click_zone_ratio:
		return Angle.MACHINE
	return -1


func _on_dialogue_started(_resource: DialogueResource) -> void:
	_is_dialogue_active = true


func _on_dialogue_ended(_resource: DialogueResource) -> void:
	_is_dialogue_active = false

########### Camera items picking up section ##############

func _handle_grab_item() -> void:
	if _picked_item != null:
		return
	
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	_ray.global_position = global_position
	# target_position is in the ray's LOCAL space, so convert the world point
	_ray.target_position = _ray.to_local(_ray.global_position + _camera.project_ray_normal(mouse_pos) * max_distance)
	_ray.force_raycast_update()
	
	if not _ray.is_colliding():
		return
	
	var item: Node3D = _ray.get_collider()
	if (item == null or not item is PickableItem):
		return
	
	_picked_item = item
	_picked_item.linear_velocity = Vector3.ZERO
	_picked_item.angular_velocity = Vector3.ZERO
	_picked_item.set_physics_enabled(false)
	_drag_height = _picked_item.global_position.y + lift_height


func _handle_ungrab_item() -> void:
	if _picked_item == null:
		return
	
	_picked_item.set_physics_enabled(true)
	_picked_item = null


## Point under the mouse on a horizontal plane at the given world height.
## Returns a Vector3, or null if the ray never reaches the plane.
func _get_mouse_point_on_plane(height: float) -> Variant:
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	var from: Vector3 = _camera.project_ray_origin(mouse_pos)
	var dir: Vector3 = _camera.project_ray_normal(mouse_pos)
	return Plane(Vector3.UP, height).intersects_ray(from, dir)
