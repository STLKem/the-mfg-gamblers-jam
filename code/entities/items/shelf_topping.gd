extends PickableItem

class_name ShelfTopping

## Local pose on the topping shelf (parent space). Prefer this over world pose.
var home_local: Vector3 = Vector3.ZERO
var _home_set: bool = false
## True when spawned from an ingredient shelf (goes into machine, not onto cup).
var is_ingredient: bool = false
## When true, drag keeps world X fixed at grab time.
var lock_drag_axis_x: bool = false


func _ready() -> void:
	super._ready()
	add_to_group("shelf_toppings")
	freeze = true
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	collision_layer = 1
	collision_mask = 1
	drag_radius = 0.09
	base_offset = 0.06


func set_home_local(local_pos: Vector3) -> void:
	home_local = local_pos
	_home_set = true


func set_home(not_transform: Transform3D) -> void:
	# Kept for callers; store as local if parented.
	if get_parent() is Node3D:
		home_local = (get_parent() as Node3D).to_local(not_transform.origin)
	else:
		home_local = not_transform.origin
	_home_set = true


func snap_home() -> void:
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	set_physics_enabled(false)
	freeze = true
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC

	if not _home_set:
		home_local = position
		_home_set = true

	position = home_local
	rotation = Vector3.ZERO
	# RigidBody can ignore a plain transform write during physics — force server state.
	PhysicsServer3D.body_set_state(
		get_rid(),
		PhysicsServer3D.BODY_STATE_TRANSFORM,
		global_transform
	)
	PhysicsServer3D.body_set_state(get_rid(), PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, Vector3.ZERO)
	PhysicsServer3D.body_set_state(get_rid(), PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3.ZERO)

	collision_layer = 1
	collision_mask = 1


func begin_drag() -> void:
	# Ignore collisions while dragged so toppings cannot stack on cups / each other.
	collision_layer = 0
	collision_mask = 0
	freeze = true
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	set_physics_enabled(false)


func try_apply_to_cup(cup: CoffeeCup) -> bool:
	if cup == null:
		return false
	if not cup.apply_topping(id):
		return false
	snap_home()
	return true
