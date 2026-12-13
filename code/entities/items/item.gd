extends RigidBody3D

class_name Item

@export var id: StringName

var tags: Array[StringName] = []

## used only to save the gravity scale
var _gravity_scale: float


func _ready() -> void:
	_gravity_scale = gravity_scale
	# Barista props should never tip over from table / item collisions.
	axis_lock_angular_x = true
	axis_lock_angular_y = true
	axis_lock_angular_z = true
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC


## Whether this item would accept the other one. Default: accepts nothing.
func can_add(_item: Item) -> bool:
	return false


## Tries to attach the item. Returns true if it was accepted.
func add(item: Item) -> bool:
	if not can_add(item):
		return false
	tags.append_array(item.get_signature())
	return true


## What this item contributes to a comparison (itself + anything it holds).
func get_signature() -> Array[StringName]:
	return [id]


## if to is true, then the item can fall, if false, the item won't fall
func set_physics_enabled(to: bool) -> void:
	if to:
		gravity_scale = _gravity_scale
	else:
		gravity_scale = 0


## Keep upright at a world position (no tilt from collisions).
func place_upright_at(world_pos: Vector3) -> void:
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	global_transform = Transform3D(Basis.IDENTITY, world_pos)
	set_physics_enabled(false)
	freeze = true
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC


## Raycast down and sit upright on the first surface (table/counter).
func snap_to_surface(xz_hint: Vector3 = Vector3.ZERO, max_drop: float = 3.0) -> void:
	var probe := xz_hint
	if probe == Vector3.ZERO:
		probe = global_position
	var from := Vector3(probe.x, probe.y + 1.5, probe.z)
	var to := Vector3(probe.x, probe.y - max_drop, probe.z)
	var query := PhysicsRayQueryParameters3D.create(from, to)
	var exclude: Array[RID] = [get_rid()]
	# Don't land on other pickables (stops cup/topping stacking piles).
	if get_tree() != null:
		for node in get_tree().get_nodes_in_group("pickable_cups"):
			if node is CollisionObject3D and node != self and is_instance_valid(node):
				exclude.append((node as CollisionObject3D).get_rid())
		for node in get_tree().get_nodes_in_group("shelf_toppings"):
			if node is CollisionObject3D and node != self and is_instance_valid(node):
				exclude.append((node as CollisionObject3D).get_rid())
		for node in get_tree().get_nodes_in_group("ingredient_items"):
			if node is CollisionObject3D and node != self and is_instance_valid(node):
				exclude.append((node as CollisionObject3D).get_rid())
		for node in get_tree().get_nodes_in_group("dragable_toppings"):
			if node is CollisionObject3D and node != self and is_instance_valid(node):
				exclude.append((node as CollisionObject3D).get_rid())
	query.exclude = exclude
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		place_upright_at(Vector3(probe.x, probe.y, probe.z))
		return
	place_upright_at(hit.position)


## True if this item's signature equals the expected list (order-independent).
func matches(expected: Array[StringName]) -> bool:
	var wanted := expected.duplicate()
	wanted.sort()
	var sig := get_signature()
	sig.sort()
	return sig == wanted
