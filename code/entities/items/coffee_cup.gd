extends PickableItem

class_name CoffeeCup

const TEMPS: Array[String] = ["cold", "room", "hot"]

var brew_temp: String = ""
var brew_base: String = ""
var brew_topping: String = ""

var _topping_visual: MeshInstance3D = null


func _ready() -> void:
	super._ready()
	add_to_group("pickable_cups")


func has_coffee() -> bool:
	return not brew_base.is_empty() and not brew_temp.is_empty()


func has_topping() -> bool:
	return not brew_topping.is_empty()


func can_accept_topping(topping_id: StringName) -> bool:
	# Allow replace: any filled cup can take a topping (swaps if one exists).
	return has_coffee() and not String(topping_id).is_empty()


func can_add(item: Item) -> bool:
	return can_accept_topping(item.id)


func add(item: Item) -> bool:
	if not can_add(item):
		return false
	apply_topping(item.id)
	return true


func apply_brew(temp: String, base: String) -> bool:
	if temp.is_empty() or base.is_empty():
		return false
	# Re-brew replaces previous coffee + topping.
	brew_temp = temp
	brew_base = base
	brew_topping = ""
	tags.clear()
	if _topping_visual != null:
		_topping_visual.queue_free()
		_topping_visual = null
	_sync_coffee_manager()
	return true


func apply_topping(topping_id: StringName) -> bool:
	if not can_accept_topping(topping_id):
		return false
	# Replace existing topping if present.
	brew_topping = String(topping_id)
	tags.clear()
	tags.append(topping_id)
	_spawn_topping_visual()
	_sync_coffee_manager()
	return true


func get_recipe() -> String:
	if not has_coffee():
		return ""
	if brew_topping.is_empty():
		return "%s-%s" % [brew_temp, brew_base]
	return "%s-%s-%s" % [brew_temp, brew_base, brew_topping]


func get_signature() -> Array[StringName]:
	var sig: Array[StringName] = [&"cup"]
	if has_coffee():
		sig.append(StringName(brew_temp))
		sig.append(StringName(brew_base))
	if has_topping():
		sig.append(StringName(brew_topping))
	return sig


func clear_brew() -> void:
	brew_temp = ""
	brew_base = ""
	brew_topping = ""
	tags.clear()
	if _topping_visual != null:
		_topping_visual.queue_free()
		_topping_visual = null
	CoffeeManager.clear_coffee_current()


func _sync_coffee_manager() -> void:
	CoffeeManager.set_from_cup(brew_temp, brew_base, brew_topping)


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
