class_name ToppingShelf
extends Node3D

############################################################################
## CONSTS/GLOBALS/ENUM
############################################################################

const TOPPING_SCENE := preload("res://code/entities/items/pickable_items/shelf_topping.tscn")

enum Kind {TOPPING, INGREDIENT }

@export var kind: Kind = Kind.TOPPING

############################################################################
## FUNCS
############################################################################

func _ready() -> void:
	_spawn_toppings()

func _spawn_toppings() -> void:
	const SPACING := 0.28
	var topping_ids := CoffeeRecipe.toppings_for(GlobalConstants.current_time_period)
	# x of the first piece, so the whole row is centred on the board
	var start_x := -SPACING * (topping_ids.size() - 1) * 0.5

	var slot := 0
	for topping in topping_ids:
		var curr_topping := TOPPING_SCENE.instantiate() as ShelfTopping
		curr_topping.id = topping
		add_child(curr_topping)
		var local_pos := Vector3(start_x + SPACING * slot, 0.08, 0.0)
		curr_topping.position = local_pos
		curr_topping.set_home_local(local_pos)
		var mesh := curr_topping.get_node_or_null("MeshInstance3D") as MeshInstance3D
		if mesh != null:
			var mat := StandardMaterial3D.new()
			mat.albedo_color = CoffeeRecipe.color_of(topping)
			mesh.material_override = mat
		curr_topping.snap_home()
		# Re-assert after the first physics frame in case the parent transform settled late.
		call_deferred("_reassert_home", curr_topping, local_pos)
		slot += 1


func _reassert_home(topping: ShelfTopping, local_pos: Vector3) -> void:
	if topping == null or not is_instance_valid(topping):
		return
	topping.set_home_local(local_pos)
	topping.snap_home()

func _item_ids() -> Array[String]:
	var period := GlobalConstants.current_time_period
	if kind == Kind.INGREDIENT:
		return CoffeeRecipe.ingredients_for(period)
	return CoffeeRecipe.toppings_for(period)


func force_all_home(except: ShelfTopping = null) -> void:
	for child in get_children():
		if child is ShelfTopping and child != except:
			(child as ShelfTopping).snap_home()
