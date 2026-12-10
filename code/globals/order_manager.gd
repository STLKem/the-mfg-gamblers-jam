extends Node

############################################################################
## SIGNALS
############################################################################
signal new_order(recipe: String)

############################################################################
## CONSTS...?
############################################################################


############################################################################
## GLOBALS
############################################################################
var _order_temp: String = ""
var _order_base: String = ""
var _order_topping: String = ""
var _order_str: String = ""

############################################################################
## FUNCS
############################################################################
# creates order
func place_order(recipe: String) -> String:

	# If no recipe is passed, make one randomly
	if recipe.is_empty():
		pass
	
	# For when we need specific recipes
	else:
		pass
	

	return recipe

# self-explanatory
func clear_order() -> void:
	_order_temp = ""
	_order_base = ""
	_order_topping = ""
	_order_str = ""

	# TODO: add logic to clear menu
	# TODO con't: should be hooked into when customer recieves their cawfeh