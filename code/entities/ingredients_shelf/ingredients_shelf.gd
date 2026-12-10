class_name IngredientShelf
extends Node3D

const INGREDIENT_SCENE 					:= preload("res://code/entities/items/pickable_items/shelf_ingredient.tscn")
const INGREDIENT_IDS: Array[StringName] = [&"caramel", &"chocolate", &"vanilla", &"cinnamon"]
const INGREDIENT_COLORS: Array[Color] 	= [
	Color(0.78, 0.48, 0.16),
	Color(0.35, 0.18, 0.08),
	Color(0.95, 0.9, 0.7),    
	Color(0.65, 0.3, 0.15),
]


func _ready() -> void:
	_spawn_toppings()


func _spawn_toppings() -> void:
	for i in INGREDIENT_IDS.size():
		var topping := INGREDIENT_SCENE.instantiate() as ShelfIngredient
		topping.id = INGREDIENT_IDS[i]

		add_child(topping)

		var local_pos := Vector3(float(i) * 0.28 - 0.42, 0.08, 0.0)

		topping.position = local_pos
		topping.set_home_local(local_pos)

		var mesh := topping.get_node_or_null("MeshInstance3D") as MeshInstance3D

		if mesh != null:
			var mat := StandardMaterial3D.new()
			mat.albedo_color = INGREDIENT_COLORS[i]
			mesh.material_override = mat
			
		topping.snap_home()
		# Re-assert after the first physics frame in case the parent transform settled late.
		call_deferred("_reassert_home", topping, local_pos)
 

func _reassert_home(topping: ShelfIngredient, local_pos: Vector3) -> void:
	if topping == null or not is_instance_valid(topping):
		return
	topping.set_home_local(local_pos)
	topping.snap_home()


func force_all_home(except: ShelfIngredient = null) -> void:
	for child in get_children():
		if child is ShelfIngredient and child != except:
			(child as ShelfIngredient).snap_home()
