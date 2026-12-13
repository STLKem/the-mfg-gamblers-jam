extends PickableItem

class_name CoffeeCup

## Local pose where topping visuals spawn (edit in coffee_test.tscn).
@onready var topping_spawn: Marker3D = $ToppingSpawn

var brew_recipe: CoffeeRecipe = CoffeeRecipe.new()

var _topping_visual: Node3D = null
var _topping_visual_scene: PackedScene = null
var _topping_visual_scale: Vector3 = Vector3.ONE


func _ready() -> void:
	super._ready()
	add_to_group("pickable_cups")


func has_coffee() -> bool:
	return not brew_recipe._base.is_empty()


func can_accept_topping(topping_id: StringName) -> bool:
	# Allow replace: any filled cup can take a topping (swaps if one exists).
	return has_coffee() and not String(topping_id).is_empty()


func apply_brew(temp: String = "", base: String = "", ingredients: Array[String] = []) -> bool:
	if temp.is_empty() or base.is_empty():
		return false
	# Re-brew replaces previous coffee + topping + ingredients.
	brew_recipe = CoffeeRecipe.new(temp, base, "", ingredients)
	tags.clear()
	_topping_visual_scene = null
	_topping_visual_scale = Vector3.ONE
	_clear_topping_visual()
	_sync_order_manager()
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
	_sync_order_manager()
	return true


func get_recipe() -> CoffeeRecipe:
	return brew_recipe


##debug delete later
func _sync_order_manager() -> void:
	OrderManager.set_from_cup(brew_recipe._temp, brew_recipe._base, brew_recipe._topping, brew_recipe._ingredients)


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


func empty() -> void:
	brew_recipe = CoffeeRecipe.new()
	tags.clear()
	_topping_visual_scene = null
	_topping_visual_scale = Vector3.ONE
	_clear_topping_visual()
	_sync_order_manager()
