extends PickableItem

class_name CoffeeCup

var brew_temp: String = ""
var brew_base: String = ""
var brew_topping: String = ""
var brew_ingredients: Array[String] = []

var _topping_visual: MeshInstance3D = null


func _ready() -> void:
	super._ready()
	add_to_group("pickable_cups")


func has_coffee() -> bool:
	return not brew_base.is_empty() and not brew_temp.is_empty()


func can_accept_topping(topping_id: StringName) -> bool:
	# Allow replace: any filled cup can take a topping (swaps if one exists).
	return has_coffee() and not String(topping_id).is_empty()


func apply_brew(temp: String, base: String, ingredients: Array[String] = []) -> bool:
	if temp.is_empty() or base.is_empty():
		return false
	# Re-brew replaces previous coffee + topping + ingredients.
	brew_temp = temp
	brew_base = base
	brew_topping = ""
	brew_ingredients = ingredients.duplicate()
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
	brew_topping = String(topping_id)
	tags.clear()
	tags.append(topping_id)
	_spawn_topping_visual()
	_sync_order_manager()
	return true


func get_recipe() -> CoffeeRecipe:
	return CoffeeRecipe.recipe_from_parts(
		brew_temp,
		brew_base,
		brew_topping,
		brew_ingredients
	)


##debug delete later
func _sync_order_manager() -> void:
	OrderManager.set_from_cup(brew_temp, brew_base, brew_topping, brew_ingredients)


func _spawn_topping_visual() -> void:
	if _topping_visual != null:
		_topping_visual.queue_free()
	_topping_visual = MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.07, 0.05, 0.07)
	_topping_visual.mesh = mesh
	var mat := StandardMaterial3D.new()
	mat.albedo_color = _color_for_topping(brew_topping)
	_topping_visual.material_override = mat
	_topping_visual.position = Vector3(0.0, 0.24, 0.0)
	add_child(_topping_visual)


func _color_for_topping(topping: String) -> Color:
	match topping:
		"cinnamon":
			return Color(0.65, 0.3, 0.15)
		"marshmallow":
			return Color(0.95, 0.85, 0.75)
		"cookies":
			return Color(0.72, 0.45, 0.22)
		"cream":
			return Color(0.98, 0.96, 0.9)
		"gear":
			return Color(0.55, 0.55, 0.58)
		"tentacle":
			return Color(0.35, 0.55, 0.28)
		"literal_fire":
			return Color(1.0, 0.35, 0.05)
		"human_eyes":
			return Color(0.85, 0.2, 0.25)
		"space_time_fabric":
			return Color(0.45, 0.35, 0.85)
		_:
			return Color(0.9, 0.3, 0.5)
