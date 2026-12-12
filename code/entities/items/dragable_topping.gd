extends PickableItem

class_name DragableTopping

## Ephemeral Top pulled from a ToppingTray. Freed on release — never snap-home.
var owner_tray: ToppingTray = null
var visual_scene: PackedScene = null
var visual_scale: Vector3 = Vector3.ONE


func _ready() -> void:
	super._ready()
	add_to_group("dragable_toppings")
	freeze = true
	freeze_mode = RigidBody3D.FREEZE_MODE_KINEMATIC
	collision_layer = 1
	collision_mask = 1
	drag_radius = 0.1
	base_offset = 0.04


## Assign the tray's topping GLB + scale for drag and cup attach.
func setup_visual(scene: PackedScene, mesh_scale: Vector3 = Vector3.ONE) -> void:
	visual_scene = scene
	visual_scale = mesh_scale
	var old := get_node_or_null("TopVisual")
	if old != null:
		old.queue_free()
	if scene == null:
		return
	var visual: Node = scene.instantiate()
	visual.name = "TopVisual"
	_flatten_instance_transforms(visual)
	if visual is Node3D:
		(visual as Node3D).scale = mesh_scale
	add_child(visual)


func _flatten_instance_transforms(node: Node) -> void:
	if node is Node3D:
		var n := node as Node3D
		n.position = Vector3.ZERO
		n.rotation = Vector3.ZERO
		n.scale = Vector3.ONE
	for child in node.get_children():
		_flatten_instance_transforms(child)


func begin_drag() -> void:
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
	if not cup.apply_topping(id, visual_scene, visual_scale):
		return false
	discard()
	return true


## Despawn after drop (tray spawns a fresh Top on next pull).
func discard() -> void:
	if is_queued_for_deletion():
		return
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	set_physics_enabled(false)
	freeze = true
	var tray := owner_tray
	owner_tray = null
	if tray != null and is_instance_valid(tray):
		tray.on_top_finished(self)
	queue_free()
