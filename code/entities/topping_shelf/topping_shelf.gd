class_name ToppingShelf
extends Node3D

############################################################################
## CONSTS/GLOBALS/ENUM
############################################################################

const TOPPING_SCENE := preload("res://code/entities/items/pickable_items/shelf_topping.tscn")
const MAX_SPACING := 0.28

enum Kind {TOPPING, INGREDIENT }

@export var kind: Kind = Kind.TOPPING
@export var time_period: GlobalConstants.TimePeriod = GlobalConstants.TimePeriod.SIXTY_S
## Usable board width along local X for fitting the full item row.
@export var board_width: float = 1.4

############################################################################
## FUNCS
############################################################################

func _ready() -> void:
	_spawn_toppings()

func _spawn_toppings() -> void:
	var topping_ids: Array[String] = _item_ids()
	var count: int = topping_ids.size()
	if count <= 0:
		return

	# Fit the full list on the board; never truncate ingredients/toppings.
	var spacing: float = MAX_SPACING
	if count > 1:
		var padded_width: float = board_width * 0.9
		spacing = minf(MAX_SPACING, padded_width / float(count - 1))
	var start_x: float = -spacing * float(count - 1) * 0.5
	var as_ingredient: bool = kind == Kind.INGREDIENT

	var slot: int = 0
	for topping in topping_ids:
		var curr_topping: ShelfTopping = TOPPING_SCENE.instantiate()
		curr_topping.id = topping
		curr_topping.is_ingredient = as_ingredient
		curr_topping.lock_drag_axis_x = as_ingredient
		add_child(curr_topping)
		var local_pos: Vector3 = Vector3(start_x + spacing * slot, 0.08, 0.0)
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
	if kind == Kind.INGREDIENT:
		return CoffeeRecipe.ingredients_for(time_period)
	return CoffeeRecipe.toppings_for(time_period)
