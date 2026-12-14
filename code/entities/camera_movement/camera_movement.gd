class_name CameraMovement
extends Node3D

## Fired when we start moving to a new angle.
signal angle_changed(angle: Angle)
## Fired after a dragged pickable is released.
signal item_dropped(item: PickableItem)

enum Angle {
	FRONT,
	MACHINE,
}

## How close the cup's center can get to walls and the machine while dragged
const CUP_DRAG_RADIUS := 0.08

@export_group("camera movement")
@export var front_marker: Marker3D
@export var machine_marker: Marker3D
@export var switch_duration: float = 0.5
@export var enable_side_click_switch: bool = true
## Narrow empty-edge strip for camera switch. Grab/click always wins over this.
@export_range(0.01, 0.45, 0.01) var side_click_zone_ratio: float = 0.06
@export_range(0.01, 0.4, 0.01) var edge_margin: float = 0.12
@export var peek_yaw_degrees: float = 3.0
@export var peek_pitch_degrees: float = 2.0
@export_group("camera grabbing")
@export var max_distance: float = 100.0
## Extra height while dragging. Cups use 0 so they stay on the table.
@export var lift_height: float = 0.0
## Higher = snappier, lower = floatier.
@export var follow_speed: float = 70.0
## How fast a dragged item rises or drops to a new surface height.
@export var height_follow_speed: float = 18.0
## Toppings can sit slightly above the shelf surface.
@export var topping_lift_height: float = 0.04
## How high a tray topping floats above the counter (clears the cup rim)
@export var tray_topping_lift_height: float = 0.15

@onready var _camera: Camera3D = $Camera3D
@onready var _ray: RayCast3D = $RayCast3D

var _current_angle: Angle = Angle.FRONT
var _switch_tween: Tween
var _is_dialogue_active: bool = false
var _picked_item: PickableItem = null

var _grab_offset: Vector3 = Vector3.ZERO
## 3D vector to track where in global space the mouse ray hit the draggable when the dragging began
var _grab_hit_point: Vector3 = Vector3.ZERO
## Height of the drag plane, fixed for the whole drag so the item's own height can't move the mouse point
var _drag_plane_y: float = 0.0

## World X frozen at grab for ingredients (Y/Z still free).
var _drag_lock_x: float = 0.0

var _drag_block_shape: SphereShape3D = SphereShape3D.new()
## True when this drag started from CupSlot — free to leave the machine body.
var _drag_from_cup_slot: bool = false

## Where the dragged item really is. Physics writes a stale pose back onto the node, so never read it from there.
var _drag_pos: Vector3 = Vector3.ZERO


func _ready() -> void:
	add_to_group("camera_movement")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if DialogueManager != null:
		DialogueManager.dialogue_started.connect(_on_dialogue_started)
		DialogueManager.dialogue_ended.connect(_on_dialogue_ended)
	if GlobalSignals != null and not GlobalSignals.cup_consumed.is_connected(_on_cup_consumed_clear_pick):
		GlobalSignals.cup_consumed.connect(_on_cup_consumed_clear_pick)
	if front_marker != null:
		snap_to_angle(Angle.FRONT)


func _process(_delta: float) -> void:
	_apply_peek()


func _physics_process(delta: float) -> void:
	_update_drag(delta)


# This function is becoming a behemoth
func _update_drag(delta: float) -> void:
	if _picked_item == null:
		return
	if not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		_handle_ungrab_item()
		return
	
	# Draaaaaaaaaaag
	_picked_item.freeze = true
	_picked_item.angular_velocity = Vector3.ZERO
	_picked_item.linear_velocity = Vector3.ZERO

	var shelf_topping := _picked_item as ShelfTopping
	var is_ingredient := (
		(shelf_topping != null and shelf_topping.is_ingredient)
		or _picked_item is IngredientItem
	)
	var is_tray_topping := _picked_item is DragableTopping
	var on_x_plane := is_ingredient

	# Ingredients: no table trace.
	# Everything else: horizontal plane at the height that was clicked.
	var point: Variant
	if on_x_plane:
		point = _get_mouse_point_on_x_plane(_drag_lock_x)
	else:
		point = _get_mouse_point_on_plane(_drag_plane_y)
	if not (point is Vector3):
		return
	
	var from: Vector3 = _drag_pos
	var to: Vector3 = (point as Vector3) + _grab_offset
	if not on_x_plane:
		# Keep the target under the cursor but out of blockers.
		to = _limit_target_to_line_of_sight(from, to, _picked_item)


	#these lerps were shamelessly stolen
	var target := from.lerp(to, 1.0 - exp(-follow_speed * delta))
	if on_x_plane:
		target.x = _drag_lock_x
		if is_ingredient:
			# Full 3D against layer-2 boxes (machine body & table walls) including from above
			target = _clamp_ingredient_through_blockers(from, target)
			target.x = _drag_lock_x
		# Don't sink through the counter/shelf surface.
		var floor_y := _sample_footprint_y(Vector3(target.x, from.y, target.z), _picked_item)
		var min_y := floor_y + _picked_item.base_offset + topping_lift_height
		target.y = maxf(target.y, min_y)
		_drag_pos = target
		_picked_item.global_transform = Transform3D(Basis.IDENTITY, target)
		return

	target = _clamp_drag_through_obstacles(from, target, _picked_item)

	var lift := lift_height
	if is_tray_topping:
		lift = tray_topping_lift_height
	elif shelf_topping != null:
		lift = topping_lift_height
	# Sample from the item's current height so the step-up limit is measured from where it is.
	var surface_y := _sample_footprint_y(Vector3(target.x, from.y, target.z), _picked_item)
	if _picked_item is CoffeeCup:
		var machine := get_tree().get_first_node_in_group("coffee_machine") as CoffeeMachine
		if machine != null and machine.is_in_coffee_machine(target):
			surface_y = maxf(surface_y, machine.get_body_lift_y())

	# No surface found under the item: hold the current height.
	var goal_y := from.y
	if not is_inf(surface_y):
		goal_y = surface_y + _picked_item.base_offset + lift
	var y_speed := height_follow_speed * (3.0 if goal_y > from.y else 1.0)
	var next_y: float = lerpf(from.y, goal_y, 1.0 - exp(-y_speed * delta))

	_drag_pos = Vector3(target.x, next_y, target.z)
	_picked_item.global_transform = Transform3D(Basis.IDENTITY, _drag_pos)
	# Keep physics body in sync so Area3D (CupServeZone) can see the dragged cup.
	if _picked_item is CoffeeCup:
		PhysicsServer3D.body_set_state(
			_picked_item.get_rid(),
			PhysicsServer3D.BODY_STATE_TRANSFORM,
			_picked_item.global_transform
		)


func _on_cup_consumed_clear_pick() -> void:
	if _picked_item is CoffeeCup:
		clear_pick()


func _unhandled_input(event: InputEvent) -> void:
	if _is_dialogue_blocking():
		return

	if event.is_action_pressed("camera_angle_left"):
		_force_drop_before_angle()
		set_angle(Angle.FRONT)
		get_viewport().set_input_as_handled()
		return

	if event.is_action_pressed("camera_angle_right"):
		_force_drop_before_angle()
		set_angle(Angle.MACHINE)
		get_viewport().set_input_as_handled()
		return

	if event is InputEventMouseButton:
		var mouse_button := event as InputEventMouseButton
		if mouse_button.button_index != MOUSE_BUTTON_LEFT:
			return

		if mouse_button.pressed:
			# Grab / button click always wins over edge camera switch.
			if _try_begin_drag():
				get_viewport().set_input_as_handled()
				return
			if _try_click_interactable():
				get_viewport().set_input_as_handled()
				return
			# Empty edge strip → change camera angle (A/D still work anywhere).
			if enable_side_click_switch:
				var side: int = _get_side_click_zone(mouse_button.position)
				if side == Angle.FRONT:
					_force_drop_before_angle()
					set_angle(Angle.FRONT)
					get_viewport().set_input_as_handled()
					return
				if side == Angle.MACHINE:
					_force_drop_before_angle()
					set_angle(Angle.MACHINE)
					get_viewport().set_input_as_handled()
					return
		else:
			if _picked_item != null:
				_handle_ungrab_item()
				get_viewport().set_input_as_handled()


## Smoothly moves the camera to another angle.
func set_angle(angle: Angle) -> void:
	if _is_dialogue_blocking():
		return
	if angle == _current_angle:
		return
	_apply_angle(angle)


## Jump straight to an angle with no animation.
func snap_to_angle(angle: Angle) -> void:
	var target_marker := _get_marker(angle)
	if target_marker == null:
		return
	if _switch_tween != null and _switch_tween.is_running():
		_switch_tween.kill()
	_current_angle = angle
	global_transform = target_marker.global_transform
	_camera.make_current()
	angle_changed.emit(angle)


# Same as set_angle, but works even during dialogue (used on timeout).
func force_set_angle(angle: Angle) -> void:
	if angle == _current_angle:
		return
	_apply_angle(angle)


func get_current_angle() -> Angle:
	return _current_angle


func get_picked_item() -> PickableItem:
	return _picked_item


func get_hover_object() -> Object:
	if _camera == null or get_viewport() == null or _is_dialogue_blocking():
		return null
	var eye := _camera.global_position
	var best_obj: Object = null
	var best_dist := INF

	var item := _raycast_pickable()
	if item != null:
		best_obj = item
		best_dist = eye.distance_to(_grab_hit_point)

	var tray_hit := _raycast_tray_hit()
	if not tray_hit.is_empty():
		var tray := _find_topping_tray(tray_hit.collider as Node)
		if tray != null:
			var tray_dist := eye.distance_to(tray_hit.position as Vector3)
			if tray_dist < best_dist:
				best_obj = tray
				best_dist = tray_dist

	var collider := _raycast_collider()
	if collider is Node:
		var node: Node = collider as Node
		while node != null:
			if node is InteractableComponent:
				var col_dist := eye.distance_to(_ray.get_collision_point())
				if col_dist < best_dist:
					best_obj = node
				break
			node = node.get_parent()

	return best_obj


func force_drop() -> void:
	if _picked_item != null:
		_handle_ungrab_item()


func release_picked_item(item: PickableItem) -> void:
	if item == null or _picked_item != item:
		return
	clear_pick()


## Drop the pick without emitting item_dropped (e.g. cup already consumed on touch-serve).
func clear_pick() -> void:
	_picked_item = null
	_drag_from_cup_slot = false


func _apply_angle(angle: Angle) -> void:
	var target_marker := _get_marker(angle)
	if target_marker == null:
		return
	
	_current_angle = angle
	
	if _switch_tween != null:
		_switch_tween.kill()
		_switch_tween = null
	
	_switch_tween = create_tween()
	_switch_tween.set_trans(Tween.TRANS_CUBIC)
	_switch_tween.set_ease(Tween.EASE_IN_OUT)
	_switch_tween.tween_property(self, "global_transform", target_marker.global_transform, switch_duration)
	_switch_tween.finished.connect(func(): angle_changed.emit(angle))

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


func _is_dialogue_blocking() -> bool:
	if not _is_dialogue_active:
		return false
	if get_tree().get_nodes_in_group("dialogue_balloon").is_empty():
		_is_dialogue_active = false
		return false
	return true


func _on_dialogue_started(_resource: DialogueResource) -> void:
	_is_dialogue_active = true
	force_drop()


func _on_dialogue_ended(_resource: DialogueResource) -> void:
	_is_dialogue_active = false


func _force_drop_before_angle() -> void:
	force_drop()


func _raycast_collider() -> Object:
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	_ray.global_position = _camera.global_position
	_ray.target_position = _ray.to_local(
		_ray.global_position + _camera.project_ray_normal(mouse_pos) * max_distance
	)
	_ray.force_raycast_update()
	if not _ray.is_colliding():
		return null
	return _ray.get_collider()


## Prefer pickables even if a static obstacle sits in front (e.g. machine body over CupSlot).
func _raycast_pickable() -> PickableItem:
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	var from: Vector3 = _camera.project_ray_origin(mouse_pos)
	var to: Vector3 = from + _camera.project_ray_normal(mouse_pos) * max_distance
	var exclude: Array[RID] = []
	for node in get_tree().get_nodes_in_group("coffee_machine"):
		if node is CollisionObject3D and is_instance_valid(node):
			exclude.append((node as CollisionObject3D).get_rid())
	var space := get_world_3d().direct_space_state
	for _i in 8:
		var query := PhysicsRayQueryParameters3D.create(from, to)
		query.collide_with_areas = false
		query.collide_with_bodies = true
		query.exclude = exclude
		var hit := space.intersect_ray(query)
		if hit.is_empty():
			return null
		var collider: Object = hit.collider
		if collider is PickableItem:
			_grab_hit_point = hit.position
			return collider as PickableItem
		# Skip non-pickable body and continue the ray.
		if collider is CollisionObject3D:
			exclude.append((collider as CollisionObject3D).get_rid())
		else:
			return null
	return null


func _try_begin_drag() -> bool:
	if _picked_item != null:
		return false
	var item := _raycast_pickable()
	var tray_hit := _raycast_tray_hit()
	if not tray_hit.is_empty():
		var eye := _camera.global_position
		if item == null or eye.distance_to(tray_hit.position) < eye.distance_to(_grab_hit_point):
			item = _try_pull_from_tray()
	if item == null:
		return false
	if item is CoffeeCup and (item as CoffeeCup).is_pouring():
		return false
	_picked_item = item
	# Stay kinematic while dragging so collisions can't flip the cup/topping.
	if item is DragableTopping:
		(item as DragableTopping).begin_drag()
	elif item is IngredientItem:
		(item as IngredientItem).begin_drag()
	elif item is ShelfTopping:
		(item as ShelfTopping).begin_drag()
	else:
		_picked_item.freeze = true
		_picked_item.freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
		_picked_item.linear_velocity = Vector3.ZERO
		_picked_item.angular_velocity = Vector3.ZERO
		_picked_item.set_physics_enabled(false)
	_picked_item.global_transform = Transform3D(Basis.IDENTITY, _picked_item.global_position)
	_drag_from_cup_slot = false
	# Keep cup at its current height while leaving the slot (don't slam to table under the machine).
	if item is CoffeeCup:
		var machine := get_tree().get_first_node_in_group("coffee_machine") as CoffeeMachine
		if machine != null:
			machine.release_cup(item as CoffeeCup)

	_drag_lock_x = _picked_item.global_position.x
	_grab_offset = Vector3.ZERO
	var is_ingredient := item is IngredientItem or (
		item is ShelfTopping and (item as ShelfTopping).is_ingredient
	)
	var on_x_plane := is_ingredient
	if on_x_plane:
		# Ingredients keep their original X while following the cursor on a vertical plane.
		var grab_point: Variant = _get_mouse_point_on_x_plane(_drag_lock_x)
		if is_ingredient and grab_point is Vector3:
			_grab_offset = _picked_item.global_position - (grab_point as Vector3)
			_grab_offset.x = 0.0
	else:
		# Everything else: measure against the exact point that was clicked.
		_drag_plane_y = _grab_hit_point.y
		_grab_offset = _picked_item.global_position - _grab_hit_point
		_grab_offset.y = 0.0

	_drag_pos = _picked_item.global_position
	if is_ingredient:
		_drag_pos.x = _drag_lock_x
	return true


## Click a ToppingTray → spawn an ephemeral Top and start dragging it.
func _try_pull_from_tray() -> PickableItem:
	var hit := _raycast_tray_hit()
	if hit.is_empty():
		return null
	var tray := _find_topping_tray(hit.collider as Node)
	if tray == null:
		return null
	_grab_hit_point = hit.position as Vector3
	var top := tray.try_pull(_grab_hit_point)
	if top == null:
		return null
	return top


func _raycast_tray_hit() -> Dictionary:
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	var from: Vector3 = _camera.project_ray_origin(mouse_pos)
	var to: Vector3 = from + _camera.project_ray_normal(mouse_pos) * max_distance
	var exclude: Array[RID] = []
	var space := get_world_3d().direct_space_state
	for _i in 12:
		var query := PhysicsRayQueryParameters3D.create(from, to)
		query.collide_with_areas = true
		query.collide_with_bodies = true
		query.exclude = exclude
		var hit := space.intersect_ray(query)
		if hit.is_empty():
			return {}
		var collider: Object = hit.collider
		if _find_topping_tray(collider as Node) != null:
			return hit
		if collider is CollisionObject3D:
			exclude.append((collider as CollisionObject3D).get_rid())
		else:
			return {}
	return {}


func _find_topping_tray(node: Node) -> ToppingTray:
	var current := node
	while current != null:
		if current is ToppingTray:
			return current as ToppingTray
		current = current.get_parent()
	return null


func _sample_surface_y(around: Vector3, exclude_item: PickableItem) -> float:
	const LAYER_WORLD := 1    # layer 1: floor, counters
	# const LAYER_BLOCKER := 2  # layer 2: table walls, machine body
	const LAYER_SHELF := 4    # layer 3: shelf surfaces
	const MAX_STEP_UP: float = 0.15
	var from := Vector3(around.x, around.y + MAX_STEP_UP, around.z)
	var to := Vector3(around.x, around.y - 3.0, around.z)
	var query := PhysicsRayQueryParameters3D.create(from, to)
	query.collision_mask = LAYER_WORLD | LAYER_SHELF
	var exclude := _pickable_exclude_rids(exclude_item)
	for node in get_tree().get_nodes_in_group("coffee_machine"):
		if node is CollisionObject3D and is_instance_valid(node):
			exclude.append((node as CollisionObject3D).get_rid())
	query.exclude = exclude
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		return float(hit.position.y)
	# Nothing under this point (e.g. past the counter edge): let the other samples decide.
	return -INF


#checks the 4 corners of the 4-gons, doesn't scale at all, but I don't rly care rn, it's a solution and im tired
func _sample_footprint_y(around: Vector3, item: PickableItem) -> float:
	var r := item.drag_radius
	var highest := _sample_surface_y(around, item)

	#heinously ugly
	var corners: Array[Vector3] = [
	Vector3(r, 0, r),
	Vector3(r, 0, -r),
	Vector3(-r, 0, r),
	Vector3(-r, 0, -r),
	]
	for corner in corners:
		highest = maxf(highest, _sample_surface_y(around + corner, item))
	return highest


func _pickable_exclude_rids(extra: PickableItem) -> Array[RID]:
	var rids: Array[RID] = []
	if extra != null:
		rids.append(extra.get_rid())
	for node in get_tree().get_nodes_in_group("pickable_cups"):
		if node is CollisionObject3D and is_instance_valid(node):
			rids.append((node as CollisionObject3D).get_rid())
	for node in get_tree().get_nodes_in_group("shelf_toppings"):
		if node is CollisionObject3D and is_instance_valid(node):
			rids.append((node as CollisionObject3D).get_rid())
	for node in get_tree().get_nodes_in_group("ingredient_items"):
		if node is CollisionObject3D and is_instance_valid(node):
			rids.append((node as CollisionObject3D).get_rid())
	for node in get_tree().get_nodes_in_group("dragable_toppings"):
		if node is CollisionObject3D and is_instance_valid(node):
			rids.append((node as CollisionObject3D).get_rid())
	return rids


## Smooths drag through obstacles.
func _clamp_drag_through_obstacles(from: Vector3, to: Vector3, item: PickableItem) -> Vector3:
	#cap per-frame travel to avoid stepping over thin walls
	const MAX_DRAG_STEP := 0.5

	var motion := Vector3(to.x - from.x, 0.0, to.z - from.z).limit_length(MAX_DRAG_STEP)
	if motion.length_squared() < 0.000001:
		return to

	motion = motion.limit_length(MAX_DRAG_STEP)

	if item is CoffeeCup:
		_drag_block_shape.radius = CUP_DRAG_RADIUS
	elif item is ShelfTopping or item is DragableTopping:
		_drag_block_shape.radius = 0.1
	else:
		_drag_block_shape.radius = 0.12

	# if in blocker alr (mostly just coffee cup, maybe smth later idk)
	if _is_drag_blocked(from, item):
		return Vector3(from.x + motion.x, to.y, from.z + motion.z)

	var pos: Vector3 = from
	pos = _advance_until_blocked(pos, Vector3(motion.x, 0.0, 0.0), item)
	pos = _advance_until_blocked(pos, Vector3(0.0, 0.0, motion.z), item) #it's fkin janky but it works
	return Vector3(pos.x, to.y, pos.z)


## Returns the spot nearest the mouse target along the camera's line of sight where the item can actually sit
func _limit_target_to_line_of_sight(from: Vector3, to: Vector3, item: PickableItem) -> Vector3:
	const STEP := 0.03
	const MAX_DISTANCE := 3.0
	const REFINE_STEPS := 6
	_drag_block_shape.radius = CUP_DRAG_RADIUS if item is CoffeeCup else 0.1

	# the line from the camera through the target
	var cam := Vector2(_camera.global_position.x, _camera.global_position.z)
	var sight := Vector2(to.x, to.z) - cam
	var sight_length := sight.length()
	if sight_length < 0.001:
		return to
	var dir := sight / sight_length

	var dist := minf(sight_length, MAX_DISTANCE)
	if _can_rest_at(cam + dir * dist, from, item):
		var open_point := cam + dir * dist
		return Vector3(open_point.x, to.y, open_point.y)

	var offset := STEP
	while dist - offset > 0.0 or dist + offset < MAX_DISTANCE:
		for side: float in [-1.0, 1.0]:
			var free_dist := dist + offset * side
			if free_dist <= 0.0 or free_dist >= MAX_DISTANCE:
				continue
			if not _can_rest_at(cam + dir * free_dist, from, item):
				continue
			var blocked_dist := free_dist - STEP * side
			for i in REFINE_STEPS:
				var mid := (free_dist + blocked_dist) * 0.5
				if _can_rest_at(cam + dir * mid, from, item):
					free_dist = mid
				else:
					blocked_dist = mid
			var edge_point := cam + dir * free_dist
			return Vector3(edge_point.x, to.y, edge_point.y)
		offset += STEP
	return Vector3(from.x, to.y, from.z)


## True if the item could sit at this (x, z) point and get there without crossing a table wall
func _can_rest_at(point: Vector2, from: Vector3, item: PickableItem) -> bool:
	const PATH_SAMPLES := 8
	var pos := Vector3(point.x, from.y, point.y)
	if _is_drag_blocked(pos, item):
		return false
	var ignore_machine := item is CoffeeCup or item is DragableTopping or item is ShelfTopping
	for i in PATH_SAMPLES:
		var t := float(i + 1) / float(PATH_SAMPLES + 1)
		if _xz_hits_drag_blocker(from.lerp(pos, t), ignore_machine):
			return false
	return true


func _is_drag_blocked(pos: Vector3, item: PickableItem) -> bool:
	if item is CoffeeCup:
		return _cup_blocked_at(pos)
	if item is DragableTopping or item is ShelfTopping:
		return _xz_hits_drag_blocker(pos, true)
	return _xz_hits_drag_blocker(pos)

func _advance_until_blocked(start: Vector3, step: Vector3, item: PickableItem) -> Vector3:
	const PATH_SLICES := 10
	var furthest_free_pos := start
	for slice in PATH_SLICES:
		var test_pos := start + step * (float(slice + 1) / float(PATH_SLICES))
		if _is_drag_blocked(test_pos, item):
			break
		furthest_free_pos = test_pos
	return furthest_free_pos


func _machine_exclude_rids() -> Array[RID]:
	var rids: Array[RID] = []
	for node in get_tree().get_nodes_in_group("coffee_machine"):
		if node is CollisionObject3D and is_instance_valid(node):
			rids.append((node as CollisionObject3D).get_rid())
	return rids


## Layer 2 drag blockers (machine BodyCollision, TableBounds). Never on click layer 1.
func _xz_hits_drag_blocker(pos: Vector3, ignore_machine: bool = false) -> bool:
	var params := PhysicsShapeQueryParameters3D.new()
	params.shape = _drag_block_shape
	params.transform = Transform3D(Basis.IDENTITY, Vector3(pos.x, pos.y + 0.08, pos.z))
	params.collision_mask = 2
	params.collide_with_areas = false
	params.collide_with_bodies = true
	if ignore_machine:
		params.exclude = _machine_exclude_rids()
	var hits := get_world_3d().direct_space_state.intersect_shape(params, 1)
	return not hits.is_empty()


## Ingredient drag: slide along layer 2 collisions in Y and Z (X stays locked)
func _clamp_ingredient_through_blockers(from: Vector3, to: Vector3) -> Vector3:
	const MAX_STEP := 0.5
	_drag_block_shape.radius = _picked_item.drag_radius
	var motion := (to - from).limit_length(MAX_STEP)
	if motion.length_squared() < 0.000001:
		return to
	# Already inside, so allow escape toward the mouse target
	if _ingredient_hits_blocker(from):
		return Vector3(_drag_lock_x, to.y, to.z)
	# One axis at a time, so a blocked axis doesn't cancel the other
	var pos := Vector3(_drag_lock_x, from.y, from.z)
	pos = _advance_ingredient_until_blocked(pos, Vector3(0.0, motion.y, 0.0))
	pos = _advance_ingredient_until_blocked(pos, Vector3(0.0, 0.0, motion.z))
	return pos


func _advance_ingredient_until_blocked(start: Vector3, step: Vector3) -> Vector3:
	const PATH_SLICES := 12
	var furthest_free_pos := start
	for slice in PATH_SLICES:
		var test_pos := start + step * (float(slice + 1) / float(PATH_SLICES))
		if _ingredient_hits_blocker(test_pos):
			break
		furthest_free_pos = test_pos
	return furthest_free_pos


func _ingredient_hits_blocker(pos: Vector3) -> bool:
	var params := PhysicsShapeQueryParameters3D.new()
	params.shape = _drag_block_shape
	params.transform = Transform3D(Basis.IDENTITY, pos)
	params.collision_mask = 2
	params.collide_with_areas = false
	params.collide_with_bodies = true
	var hits := get_world_3d().direct_space_state.intersect_shape(params, 1)
	return not hits.is_empty()


func _try_click_interactable() -> bool:
	var collider := _raycast_collider()
	if collider == null:
		return false
	var node: Node = collider as Node
	while node != null:
		if node is InteractableComponent and node.has_method("interact"):
			(node as InteractableComponent).interact()
			return true
		node = node.get_parent()
	return false


func _handle_ungrab_item() -> void:
	if _picked_item == null:
		return
	if is_instance_valid(_picked_item):
		_picked_item.global_position = _drag_pos
	var item := _picked_item
	_picked_item = null
	_drag_from_cup_slot = false
	item_dropped.emit(item)
	if item is DragableTopping and is_instance_valid(item):
		# Ephemeral pull from a tray despawn next grab spawns a new Top.
		(item as DragableTopping).discard()
	elif item is ShelfTopping and is_instance_valid(item):
		# Shelf toppings always return to their slot after any drop
		var topping := item as ShelfTopping
		topping.snap_home()
		topping.call_deferred("snap_home")
	elif item is IngredientItem and is_instance_valid(item):
		(item as IngredientItem).return_home()


func _get_mouse_point_on_plane(height: float) -> Variant:
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	var from: Vector3 = _camera.project_ray_origin(mouse_pos)
	var dir: Vector3 = _camera.project_ray_normal(mouse_pos)
	return Plane(Vector3.UP, height).intersects_ray(from, dir)


## Mouse ray vs vertical plane at world X (ingredient drag: free Y/Z).
func _get_mouse_point_on_x_plane(x: float) -> Variant:
	var mouse_pos: Vector2 = get_viewport().get_mouse_position()
	var from: Vector3 = _camera.project_ray_origin(mouse_pos)
	var dir: Vector3 = _camera.project_ray_normal(mouse_pos)
	return Plane(Vector3.RIGHT, x).intersects_ray(from, dir)

# umidh contributions (please feel free to move location if this spot is not appropriate)
func _cup_blocked_at(pos: Vector3) -> bool:
	if _xz_hits_drag_blocker(pos, true):
		return true
	var machine := get_tree().get_first_node_in_group("coffee_machine") as CoffeeMachine
	return machine != null and machine.blocks_cup(pos, _drag_block_shape.radius)
