@tool
class_name ToppingTray
extends Node3D

############################################################################
## CONSTS/GLOBALS/ENUM
############################################################################

const DRAGABLE_TOPPING_SCENE := preload("res://code/entities/items/pickable_items/dragable_topping.tscn")

## Copied from CoffeeRecipe TOPPING_60S + TOPPING_FUTURE (do not edit recipes).
enum ToppingId {
	# 60s
	CINNAMON,
	MARSHMALLOW,
	COOKIES,
	CREAM,
	# Future
	GEAR,
	TENTACLE,
	LITERAL_FIRE,
	HUMAN_EYES,
	SPACE_TIME_FABRIC,
}

const TOPPING_KEYS: Dictionary[ToppingId, String] = {
	ToppingId.CINNAMON: "cinnamon",
	ToppingId.MARSHMALLOW: "marshmallow",
	ToppingId.COOKIES: "cookies",
	ToppingId.CREAM: "cream",
	ToppingId.GEAR: "gear",
	ToppingId.TENTACLE: "tentacle",
	ToppingId.LITERAL_FIRE: "literal_fire",
	ToppingId.HUMAN_EYES: "human_eyes",
	ToppingId.SPACE_TIME_FABRIC: "space_time_fabric",
}

@export var topping_id: ToppingId = ToppingId.COOKIES

## Tray GLB / PackedScene shown on the counter.
@export var tray_scene: PackedScene:
	set(value):
		tray_scene = value
		_rebuild_tray_visual()

## Scale of the tray instance only.
@export var tray_scale: Vector3 = Vector3.ONE:
	set(value):
		tray_scale = value
		_rebuild_tray_visual()

## Top GLB / PackedScene for drag + cup visual.
@export var topping_scene: PackedScene
## Scale for dragged Top + cup visual only.
@export var topping_scale: Vector3 = Vector3.ONE

var _active: DragableTopping = null


############################################################################
## FUNCS
############################################################################

func _ready() -> void:
	add_to_group("topping_trays")
	_rebuild_tray_visual()
	var click_area := get_node_or_null("ClickArea") as Area3D
	if click_area != null and not Engine.is_editor_hint():
		click_area.collision_layer = 1
		click_area.collision_mask = 0
		click_area.monitoring = false
		click_area.monitorable = false


func _rebuild_tray_visual() -> void:
	if not is_inside_tree():
		return

	var old := get_node_or_null("TrayModel")
	if old != null:
		old.free()

	if tray_scene == null:
		return

	var inst: Node = tray_scene.instantiate()
	inst.name = "TrayModel"
	# GLBs often bake world pos/scale on nodes — zero them so this node's transform wins.
	_flatten_instance_transforms(inst)
	if inst is Node3D:
		(inst as Node3D).scale = tray_scale
	add_child(inst)
	# Do NOT set owner — avoids saving a duplicate into the level scene.


func _flatten_instance_transforms(node: Node) -> void:
	if node is Node3D:
		var n := node as Node3D
		n.position = Vector3.ZERO
		n.rotation = Vector3.ZERO
		n.scale = Vector3.ONE
	for child in node.get_children():
		_flatten_instance_transforms(child)


func get_topping_key() -> String:
	return TOPPING_KEYS.get(topping_id, "")


## Spawn a Top for this drag, or null if this tray is already busy / misconfigured.
func try_pull(hit_point: Vector3 = Vector3.ZERO) -> DragableTopping:
	if Engine.is_editor_hint():
		return null
	if _active != null and is_instance_valid(_active):
		return null
	var key := get_topping_key()
	if topping_scene == null or key.is_empty():
		push_warning("ToppingTray '%s': topping_scene / topping_id missing" % name)
		return null

	var top: DragableTopping = DRAGABLE_TOPPING_SCENE.instantiate()
	top.id = StringName(key)
	top.owner_tray = self
	top.setup_visual(topping_scene, topping_scale)

	var host: Node = get_parent()
	if host == null:
		host = self
	host.add_child(top)

	var origin := hit_point
	if origin == Vector3.ZERO:
		origin = get_pull_origin()
	top.global_position = origin
	top.rotation = Vector3.ZERO
	_active = top
	return top


func get_pull_origin() -> Vector3:
	var click_area := get_node_or_null("ClickArea") as Area3D
	if click_area != null:
		var shape_node := click_area.get_node_or_null("CollisionShape3D") as Node3D
		if shape_node != null:
			return shape_node.global_position
		return click_area.global_position
	var model := get_node_or_null("TrayModel") as Node3D
	if model != null:
		return model.global_position + Vector3(0.0, 0.08, 0.0)
	return global_position + Vector3(0.0, 0.08, 0.0)


func on_top_finished(top: DragableTopping) -> void:
	if _active == top:
		_active = null
