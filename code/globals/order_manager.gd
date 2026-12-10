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
func place_order(recipe_string: String = "") -> String:

	var recipe: CoffeeRecipe

	#empty key indicated a random drink
	if recipe_string.is_empty():
		recipe = CoffeeRecipe.gen_random_recipe()
	else:
		recipe = CoffeeRecipe.recipe_from_key(recipe_string)
		if not recipe.is_valid():
			push_warning("OrderManager: %s is not a valid recipe key" % recipe_string)
			recipe = CoffeeRecipe.gen_random_recipe()
	
	_order = recipe
	var key := recipe.to_key()
	CoffeeManager.set_coffee_needed(key)
	order_changed.emit(key)
	GlobalSignals.order_placed.emit(key)
	return key


func has_active_order() -> bool:
	return _order != null


func get_order_key() -> String:
	return _order.to_key() if _order != null else ""


func get_order_speech_dialogue() -> String:
	return _order.to_speech() if _order != null else ""

#returns true if created order matches expected order, false otherwise
func resolve_order(served_key: String) -> bool:
	var success: bool = _order != null and _order.matches(CoffeeRecipe.recipe_from_key(served_key))
	GlobalSignals.order_resolved.emit(success)
	return success


# self-explanatory
func clear_order() -> void:
	_order = null
	# clears current cup too, unsure if right choice but it feels right rn
	CoffeeManager.clear_order()  
	order_changed.emit("")
	# TODO: add logic to clear the menu UI element
	# TODO con't: should be hooked into when customer recieves their cawfeh