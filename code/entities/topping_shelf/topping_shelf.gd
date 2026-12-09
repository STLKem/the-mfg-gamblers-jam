class_name ToppingShelf
extends Node3D

const TOPPING_SCENE := preload("res://code/entities/items/pickable_items/shelf_topping.tscn")
const TOPPING_IDS: Array[StringName] = [&"caramel", &"chocolate", &"vanilla", &"cinnamon"]
const TOPPING_COLORS: Array[Color] = [
	Color(0.78, 0.48, 0.16),
	Color(0.35, 0.18, 0.08),
	Color(0.95, 0.9, 0.7),
	Color(0.65, 0.3, 0.15),
]


func _ready() -> void:
	_spawn_toppings()


func _spawn_toppings() -> void:
	for i in TOPPING_IDS.size():
		var topping := TOPPING_SCENE.instantiate() as ShelfTopping
		topping.id = TOPPING_IDS[i]
		add_child(topping)
		var local_pos := Vector3(float(i) * 0.28 - 0.42, 0.08, 0.0)
		topping.position = local_pos
		topping.set_home_local(local_pos)
		var mesh := topping.get_node_or_null("MeshInstance3D") as MeshInstance3D
		if mesh != null:
			var mat := StandardMaterial3D.new()
			mat.albedo_color = TOPPING_COLORS[i]
			mesh.material_override = mat
		topping.snap_home()
		# Re-assert after the first physics frame in case the parent transform settled late.
		call_deferred("_reassert_home", topping, local_pos)


func _reassert_home(topping: ShelfTopping, local_pos: Vector3) -> void:
	if topping == null or not is_instance_valid(topping):
		return
	topping.set_home_local(local_pos)
	topping.snap_home()


func force_all_home(except: ShelfTopping = null) -> void:
	for child in get_children():
		if child is ShelfTopping and child != except:
			(child as ShelfTopping).snap_home()
