class_name ToppingShelf
extends Node3D

const TOPPING_SCENE := preload("res://code/entities/items/pickable_items/shelf_topping.tscn")

const TOPPING_COLORS: Dictionary[String, Color] = {
	"cinnamon": Color(0.65, 0.3, 0.15),
	"marshmallow": Color(0.95, 0.85, 0.75),
	"cookies": Color(0.72, 0.45, 0.22),
	"cream": Color(0.98, 0.96, 0.9),
	"gear": Color(0.55, 0.55, 0.58),
	"tentacle": Color(0.35, 0.55, 0.28),
	"literal_fire": Color(1.0, 0.35, 0.05),
	"human_eyes": Color(0.85, 0.2, 0.25),
	"space_time_fabric": Color(0.45, 0.35, 0.85),
}

func _ready() -> void:
	_spawn_toppings()


func _spawn_toppings() -> void:
	var topping_ids := CoffeeRecipe.toppings_for(GlobalConstants.current_time_period)
	for i in topping_ids.size():
		var topping_id := topping_ids[i]
		var topping := TOPPING_SCENE.instantiate() as ShelfTopping
		topping.id = topping_id
		add_child(topping)
		var local_pos := Vector3(float(i) * 0.28 - 0.42, 0.08, 0.0)
		topping.position = local_pos
		topping.set_home_local(local_pos)
		var mesh := topping.get_node_or_null("MeshInstance3D") as MeshInstance3D
		if mesh != null:
			var mat := StandardMaterial3D.new()
			mat.albedo_color = TOPPING_COLORS.get(topping_id, Color(0.9, 0.3, 0.5))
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
