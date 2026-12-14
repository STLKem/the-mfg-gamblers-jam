extends PickableItem

class_name CoffeeCup

## Local pose where topping visuals spawn (edit in coffee_test.tscn).
@onready var topping_spawn: Marker3D = $ToppingSpawn
@onready var _liquid: MeshInstance3D = $Liquid
@onready var _topping_arrow: Label3D = $ToppingArrow

var brew_recipe: CoffeeRecipe = CoffeeRecipe.new()

var _topping_visual: Node3D = null
var _topping_visual_scene: PackedScene = null
var _topping_visual_scale: Vector3 = Vector3.ONE
var _arrow_base_y: float = 0.0
var _liquid_rest_y: float = 0.0
var _fill_tween: Tween


func _ready() -> void:
	super._ready()
	add_to_group("pickable_cups")
	if _liquid != null:
		_liquid_rest_y = _liquid.position.y
		_liquid.visible = has_coffee()
	if _topping_arrow != null:
		_arrow_base_y = _topping_arrow.position.y
		_topping_arrow.visible = false


func _process(_delta: float) -> void:
	if _topping_arrow == null:
		return
	var camera := get_tree().get_first_node_in_group("camera_movement") as CameraMovement
	var holding_topping := false
	if camera != null:
		var picked := camera.get_picked_item()
		holding_topping = picked is DragableTopping or (picked is ShelfTopping and not (picked as ShelfTopping).is_ingredient)
	_topping_arrow.visible = holding_topping
	if holding_topping:
		_topping_arrow.position.y = _arrow_base_y + sin(Time.get_ticks_msec() * 0.006) * 0.035


func has_coffee() -> bool:
	return not brew_recipe._base.is_empty()


func can_accept_topping(topping_id: StringName) -> bool:
	# Allow replace: any cup (empty or filled) can take a topping.
	return not String(topping_id).is_empty()


func apply_brew(temp: String = "", base: String = "", ingredients: Array[String] = []) -> bool:
	if temp.is_empty() or base.is_empty():
		return false
	# Re-brew replaces previous coffee + ingredients while keeping any applied topping.
	var existing_topping := brew_recipe.get_topping()
	brew_recipe = CoffeeRecipe.new(temp, base, existing_topping, ingredients)
	if _liquid != null:
		_liquid.visible = true
	return true


func apply_topping(
		topping_id: StringName,
		visual_scene: PackedScene = null,
		visual_scale: Vector3 = Vector3.ONE
) -> bool:
	if not can_accept_topping(topping_id):
		return false
	# Replace existing topping if present.
	brew_recipe = CoffeeRecipe.new(
		brew_recipe.get_temp(),
		brew_recipe.get_base(),
		String(topping_id),
		brew_recipe.get_ingredients()
	)
	tags.clear()
	tags.append(topping_id)
	_topping_visual_scene = visual_scene
	_topping_visual_scale = visual_scale
	_spawn_topping_visual()
	return true


func get_recipe() -> CoffeeRecipe:
	return brew_recipe


func _topping_spawn_local() -> Vector3:
	if topping_spawn != null:
		return topping_spawn.position
	return Vector3(0.0, 0.02, 0.0)


func _spawn_topping_visual() -> void:
	_clear_topping_visual()
	var spawn_pos := _topping_spawn_local()
	if _topping_visual_scene != null:
		var visual: Node = _topping_visual_scene.instantiate()
		_reset_instance_root_transform(visual)
		if visual is Node3D:
			var n := visual as Node3D
			n.scale = _topping_visual_scale
			n.position = spawn_pos
			_topping_visual = n
		else:
			_topping_visual = Node3D.new()
			_topping_visual.position = spawn_pos
			_topping_visual.add_child(visual)
		add_child(_topping_visual)
		return

	# Fallback for shelf toppings / no scene provided.
	var mesh_inst := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.07, 0.05, 0.07)
	mesh_inst.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = CoffeeRecipe.color_of(brew_recipe._topping)
	mesh_inst.material_override = mat
	mesh_inst.position = spawn_pos
	_topping_visual = mesh_inst
	add_child(_topping_visual)


func _reset_instance_root_transform(node: Node) -> void:
	if node is Node3D:
		var instance := node as Node3D
		instance.position = Vector3.ZERO
		instance.rotation = Vector3.ZERO
		instance.scale = Vector3.ONE


func _clear_topping_visual() -> void:
	if _topping_visual != null:
		_topping_visual.queue_free()
		_topping_visual = null


func is_pouring() -> bool:
	return _fill_tween != null and _fill_tween.is_valid() and _fill_tween.is_running()


func empty() -> void:
	if _fill_tween != null:
		_fill_tween.kill()
		_fill_tween = null
	brew_recipe = CoffeeRecipe.new()
	tags.clear()
	_topping_visual_scene = null
	_topping_visual_scale = Vector3.ONE
	_clear_topping_visual()
	if _liquid != null:
		_liquid.visible = false


# the coffee visual rise from the bottom of the cup over duration seconds
func play_fill(duration: float) -> void:
	if _liquid == null:
		return
	if _fill_tween != null:
		_fill_tween.kill()
	var mesh := _liquid.mesh as CylinderMesh
	var bottom_y := _liquid_rest_y - mesh.height * 0.5
	# the cup is narrower at the bottom, so the liquid has to start narrower too
	var narrow := mesh.bottom_radius / mesh.top_radius
	_liquid.visible = true
	_liquid.scale = Vector3(narrow, 0.05, narrow)
	_liquid.position.y = bottom_y + mesh.height * 0.025
	_fill_tween = create_tween().set_parallel()
	_fill_tween.tween_property(_liquid, "scale", Vector3.ONE, duration)
	_fill_tween.tween_property(_liquid, "position:y", _liquid_rest_y, duration)
