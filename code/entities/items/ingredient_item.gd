@tool
extends PickableItem

class_name IngredientItem

@export_enum(
	"chocolate",
	"milk",
	"sugar",
	"almond",
	"nutmeg",
	"philippe_hot_water",
	"concrete",
	"sulfuric_acid",
	"gunpowder",
	"motor_oil",
	"uranium_powder",
	"anti_matter",
	"classified_meat",
	"diesel",
	"matcha",
	"pure_caffeine",
	"blood"
)
var ingredient_id: String = "chocolate"



@export var visual_scene: PackedScene:
	set(value):
		visual_scene = value
		_rebuild_visual()

@export var visual_scale: Vector3 = Vector3(0.65, 0.65, 0.65):
	set(value):
		visual_scale = value
		_rebuild_visual()

var _home_transform: Transform3D
var _home_transform_saved: bool = false
## The slide-back-to-shelf animation
var _home_tween: Tween


func _ready() -> void:
	if Engine.is_editor_hint():
		_rebuild_visual()
		return
	super._ready()
	id = StringName(ingredient_id)
	add_to_group("ingredient_items")
	freeze = true
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	collision_layer = 1
	collision_mask = 1
	drag_radius = 0.055
	base_offset = 0.06
	_rebuild_visual()
	_home_transform = global_transform
	_home_transform_saved = true


func _rebuild_visual() -> void:
	var visual_root := get_node_or_null("VisualRoot") as Node3D
	if visual_root == null:
		return
	for child in visual_root.get_children():
		child.free()
	if visual_scene == null:
		return

	var visual := visual_scene.instantiate()
	visual.name = "IngredientModel"
	_reset_instance_root_transform(visual)
	if visual is Node3D:
		(visual as Node3D).scale = visual_scale
	visual_root.add_child(visual)


func _reset_instance_root_transform(node: Node) -> void:
	if node is Node3D:
		var instance := node as Node3D
		instance.position = Vector3.ZERO
		instance.rotation = Vector3.ZERO
		instance.scale = Vector3.ONE


func begin_drag() -> void:
	if _home_tween != null:
		_home_tween.kill()
		_home_tween = null
	collision_layer = 0
	collision_mask = 0
	freeze = true
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	set_physics_enabled(false)


func snap_home() -> void:
	if not _home_transform_saved:
		return
	if _home_tween != null:
		_home_tween.kill()
		_home_tween = null
	_apply_home_transform()
	if is_inside_tree():
		call_deferred("_apply_home_transform")

## Slides back to the shelf spot, then locks in with snap_home
func return_home(duration: float = 0.15) -> void:
	if not _home_transform_saved:
		return
	if _home_tween != null:
		_home_tween.kill()
	_home_tween = null

	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	set_physics_enabled(false)
	freeze = true
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	collision_layer = 0
	collision_mask = 0

	_home_tween = create_tween()
	_home_tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	_home_tween.set_ease(Tween.EASE_OUT)
	_home_tween.set_trans(Tween.TRANS_QUAD)
	_home_tween.tween_property(self, "global_position", _home_transform.origin, maxf(duration, 0.0))
	_home_tween.tween_callback(_finish_return_home)


func _finish_return_home() -> void:
	_home_tween = null
	snap_home()


func _apply_home_transform() -> void:
	if not _home_transform_saved or not is_inside_tree():
		return
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	set_physics_enabled(false)
	freeze = true
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	global_transform = _home_transform
	PhysicsServer3D.body_set_state(
		get_rid(),
		PhysicsServer3D.BODY_STATE_TRANSFORM,
		_home_transform
	)
	PhysicsServer3D.body_set_state(get_rid(), PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, Vector3.ZERO)
	PhysicsServer3D.body_set_state(get_rid(), PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3.ZERO)
	collision_layer = 1
	collision_mask = 1
