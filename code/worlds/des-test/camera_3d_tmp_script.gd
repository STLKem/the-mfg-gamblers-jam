extends Camera3D

@export var max_distance: float = 100.0
@export var ray: RayCast3D
## How high above its original position the item is lifted while dragged.
@export var lift_height: float = 1.5
## Higher = snappier, lower = floatier.
@export var follow_speed: float = 20.0

var picked_item: PickableItem = null
var _drag_height: float = 0.0


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("grab_item"):
		_handle_grab_item()
	elif event.is_action_pressed("ungrab_item"):
		_handle_ungrab_item()


func _physics_process(delta: float) -> void:
	if picked_item == null:
		return
	
	var point: Variant = _get_mouse_point_on_plane(_drag_height)
	if point is Vector3:
		var target: Vector3 = point
		picked_item.global_position = picked_item.global_position.lerp(
			target, clampf(follow_speed * delta, 0.0, 1.0)
		)


func _handle_grab_item() -> void:
	if picked_item != null:
		return
	
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	ray.global_position = global_position
	# target_position is in the ray's LOCAL space, so convert the world point
	ray.target_position = ray.to_local(ray.global_position + project_ray_normal(mouse_pos) * max_distance)
	ray.force_raycast_update()
	
	if not ray.is_colliding():
		return
	
	var item := ray.get_collider()
	if (item == null or not item is PickableItem):
		return
	
	picked_item = item
	picked_item.linear_velocity = Vector3.ZERO
	picked_item.angular_velocity = Vector3.ZERO
	picked_item.set_physics_enabled(false)
	_drag_height = picked_item.global_position.y + lift_height


func _handle_ungrab_item() -> void:
	if picked_item == null:
		return
	
	picked_item.set_physics_enabled(true)
	picked_item = null


## Point under the mouse on a horizontal plane at the given world height.
## Returns a Vector3, or null if the ray never reaches the plane.
func _get_mouse_point_on_plane(height: float) -> Variant:
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	var from: Vector3 = project_ray_origin(mouse_pos)
	var dir: Vector3 = project_ray_normal(mouse_pos)
	return Plane(Vector3.UP, height).intersects_ray(from, dir)
