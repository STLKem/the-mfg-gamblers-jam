extends Node

## SIGNALS
signal new_order(recipe: String)


## CONSTS
const TEMP: Array[String] = ["cold", "room", "hot"]
const BASE_COFFEE: Array[String] = ["espresso", "latte", "cappuccino", "americano", "mocha"] #eggnog?
const TOPPING: Array[String] = ["caramel", "chocolate", "vanilla", "cinnamon"] #nutmeg?


## GLOBALS
var _order_temp: String = ""
var _order_base: String = ""
var _order_topping: String = ""
var _order_str: String = ""

## FUNCS
func place_order(recipe: String) -> String:
	# If no recipe is passed, make one randomly
	if recipe.is_empty():
		_order_temp = TEMP.pick_random() 
		_order_base = BASE_COFFEE.pick_random() 
		_order_topping = TOPPING.pick_random()
		_order_str = "%s %s %s" %  [_order_temp, _order_base, _order_topping]
		recipe = _order_str
	
	# For when we need specific recipes
	else:
		var recipe_arr := recipe.split(" ", false, 3) as PackedStringArray # TODO : Will need to handle the space in room temp somehow
		_order_temp = recipe_arr[0]
		_order_base = recipe_arr[1] 
		_order_topping = recipe_arr[2]
	
	return recipe

func clear_order() -> void:
	_order_temp = ""
	_order_base = ""
	_order_topping = ""
	_order_str = ""

	# TODO: add logic to clear menu
	# TODO con't: should be hooked into when customer recieves their cawfee