extends Camera3D

@export var max_distance: float = 100.0
@export var ray: RayCast3D
## How high above its original position the item is lifted while dragged.
@export var lift_height: float = 1.5
## Higher = snappier, lower = floatier.
@export var follow_speed: float = 20.0

var picked_item: PickableItem = null
var _drag_height: float = 0.0


func _ready() -> void:
	if ray != null:
		ray.collide_with_areas = true
		ray.collide_with_bodies = true


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse := event as InputEventMouseButton
		if mouse.button_index != MOUSE_BUTTON_LEFT:
			return
		if mouse.pressed:
			_handle_grab_item()
		elif picked_item != null:
			_handle_ungrab_item()


func _physics_process(delta: float) -> void:
	if picked_item == null:
		return
	var point: Variant = _get_mouse_point_on_plane(_drag_height)
	if point is Vector3:
		picked_item.global_position = picked_item.global_position.lerp(
			point, clampf(follow_speed * delta, 0.0, 1.0)
		)


func _handle_grab_item() -> void:
	if picked_item != null or ray == null:
		return
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	ray.global_position = global_position
	ray.target_position = ray.to_local(ray.global_position + project_ray_normal(mouse_pos) * max_distance)
	ray.force_raycast_update()
	if not ray.is_colliding():
		return
	var item := ray.get_collider()
	if item == null or not item is PickableItem:
		return
	picked_item = item
	picked_item.freeze = false
	picked_item.linear_velocity = Vector3.ZERO
	picked_item.angular_velocity = Vector3.ZERO
	picked_item.set_physics_enabled(false)
	_drag_height = picked_item.global_position.y + lift_height


func _handle_ungrab_item() -> void:
	if picked_item == null:
		return
	if picked_item is ShelfTopping:
		(picked_item as ShelfTopping).snap_home()
	if picked_item is ShelfIngredient:
		(picked_item as ShelfIngredient).snap_home()
	else:
		picked_item.set_physics_enabled(true)
		picked_item.freeze = false
	picked_item = null


func _get_mouse_point_on_plane(height: float) -> Variant:
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	var from: Vector3 = project_ray_origin(mouse_pos)
	var dir: Vector3 = project_ray_normal(mouse_pos)
	return Plane(Vector3.UP, height).intersects_ray(from, dir)
