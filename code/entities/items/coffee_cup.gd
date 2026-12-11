extends PickableItem

class_name CoffeeCup

var brew_recipe: CoffeeRecipe = CoffeeRecipe.new()

var _topping_visual: MeshInstance3D = null


func _ready() -> void:
	super._ready()
	add_to_group("pickable_cups")


func has_coffee() -> bool:
	return not brew_recipe._base.is_empty() and not brew_recipe._temp.is_empty()


func can_accept_topping(topping_id: StringName) -> bool:
	# Allow replace: any filled cup can take a topping (swaps if one exists).
	return has_coffee() and not String(topping_id).is_empty()


func apply_brew(temp: String = "", base: String = "", ingredients: Array[String] = []) -> bool:
	if temp.is_empty() or base.is_empty():
		return false
	# Re-brew replaces previous coffee + topping + ingredients.
	brew_recipe._temp = temp
	brew_recipe._base = base
	brew_recipe._topping = ""
	brew_recipe._ingredients = ingredients.duplicate()
	tags.clear()
	if _topping_visual != null:
		_topping_visual.queue_free()
		_topping_visual = null
	_sync_order_manager()
	return true


func apply_topping(topping_id: StringName) -> bool:
	if not can_accept_topping(topping_id):
		return false
	# Replace existing topping if present.
	brew_recipe._topping = String(topping_id)
	tags.clear()
	tags.append(topping_id)
	_spawn_topping_visual()
	_sync_order_manager()
	return true


func get_recipe() -> CoffeeRecipe:
	return CoffeeRecipe.recipe_from_parts(
		brew_recipe._temp,
		brew_recipe._base,
		brew_recipe._topping,
		brew_recipe._ingredients
	)


##debug delete later
func _sync_order_manager() -> void:
	OrderManager.set_from_cup(brew_recipe._temp, brew_recipe._base, brew_recipe._topping, brew_recipe._ingredients)


func _spawn_topping_visual() -> void:
	if _topping_visual != null:
		_topping_visual.queue_free()
	_topping_visual = MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.07, 0.05, 0.07)
	_topping_visual.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = _color_for_topping(brew_recipe._topping)
	_topping_visual.material_override = mat
	_topping_visual.position = Vector3(0.0, 0.24, 0.0)
	add_child(_topping_visual)


func _color_for_topping(topping: String) -> Color:
	match topping:
		"caramel":
			return Color(0.78, 0.48, 0.16)
		"chocolate":
			return Color(0.35, 0.18, 0.08)
		"vanilla":
			return Color(0.95, 0.9, 0.7)
		"cinnamon":
			return Color(0.65, 0.3, 0.15)
		_:
			return Color(0.9, 0.3, 0.5)
