extends Node

############################################################################
## SIGNALS
############################################################################
signal order_changed(display_key: String)
signal current_changed(display_key: String)

############################################################################
## GLOBALS
############################################################################
var _order: CoffeeRecipe
## current is only for debuging, can be deleted later(every function with current)
var _current: CoffeeRecipe

############################################################################
## FUNCS
############################################################################

# Creates order from structured parts. Empty temp/base means generate random (60s = 2 ingredients).
func place_order(recipe: CoffeeRecipe) -> String:
	_order = recipe
	clear_current()
	var key := recipe.to_key()
	order_changed.emit(key)
	GlobalSignals.order_placed.emit(key)
	return key


func has_active_order() -> bool:
	return _order != null


func get_order_key() -> String:
	return _order.to_key() if _order != null else ""


func get_current_key() -> String:
	return _current.to_key() if _current != null else ""

##debug delete later
func set_from_cup(
		temp: String,
		base: String,
		topping: String = "",
		ingredients: Array[String] = []
) -> void:
	_current = CoffeeRecipe.recipe_from_parts(temp, base, topping, ingredients)
	current_changed.emit(get_current_key())

##debug delete later
func clear_current() -> void:
	if _current == null:
		current_changed.emit("")
		return
	_current = null
	current_changed.emit("")


# Returns true if served recipe matches the active order.
func resolve_order(served: CoffeeRecipe) -> bool:
	var success: bool = _order != null and _order.matches(served)
	GlobalSignals.order_resolved.emit(success)
	return success


func clear_order() -> void:
	_order = null
	_current = null
	order_changed.emit("")
	current_changed.emit("")
