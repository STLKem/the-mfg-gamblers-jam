extends Node

############################################################################
## SIGNALS
############################################################################
signal order_changed(recipe: String)

############################################################################
## CONSTS...?
############################################################################


############################################################################
## GLOBALS
############################################################################
var _order: CoffeeRecipe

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
	_order = null
	# clears current cup too, unsure if right choice but it feels right rn
	CoffeeManager.clear_order()  
	order_changed.emit("")
	# TODO: add logic to clear the menu UI element
	# TODO con't: should be hooked into when customer recieves their cawfeh