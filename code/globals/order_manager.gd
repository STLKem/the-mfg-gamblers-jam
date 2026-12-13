extends Node

############################################################################
## SIGNALS
############################################################################
signal order_changed(display_key: String)

############################################################################
## GLOBALS
############################################################################
var _order: CoffeeRecipe

############################################################################
## FUNCS
############################################################################

# Creates order from structured parts. Empty temp/base means generate random (60s = 2 ingredients).
func place_order(recipe: CoffeeRecipe) -> String:
	_order = recipe
	var key := recipe.to_key()
	order_changed.emit(key)
	GlobalSignals.order_placed.emit(key)
	return key


func has_active_order() -> bool:
	return _order != null


func get_order_key() -> String:
	return _order.to_key() if _order != null else ""


# Returns true if served recipe matches the active order.
func resolve_order(served: CoffeeRecipe) -> bool:
	var success: bool = _order != null and _order.matches(served)
	GlobalSignals.order_resolved.emit(success)
	return success


func clear_order() -> void:
	_order = null
	order_changed.emit("")
