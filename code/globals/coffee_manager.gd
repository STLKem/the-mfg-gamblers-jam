extends Node

signal coffee_changed(new_coffee: String)
signal current_coffee_updated(new_current: String)

@export var item_sprites: Dictionary[String, Texture2D] = {}

var coffee_needed: String = ""
var coffee_current: String = ""

var _base_coffee: String = ""
var _topping: String = ""


func set_coffee_needed(coffee_new: String) -> void:
	if coffee_needed == coffee_new:
		return
	coffee_needed = coffee_new
	coffee_changed.emit(coffee_needed)


func add_coffee(coffee_new: String) -> void:
	if coffee_new.is_empty():
		return
	_base_coffee = coffee_new
	_rebuild_current_coffee()


func add_topping(topping_new: String) -> void:
	if topping_new.is_empty() or _base_coffee.is_empty():
		return
	_topping = topping_new
	_rebuild_current_coffee()


func remove_topping() -> void:
	if _topping.is_empty():
		return
	_topping = ""
	_rebuild_current_coffee()


func clear_coffee_current() -> void:
	_base_coffee = ""
	_topping = ""
	coffee_current = ""
	current_coffee_updated.emit(coffee_current)


func clear_order() -> void:
	if not coffee_needed.is_empty():
		coffee_needed = ""
		coffee_changed.emit(coffee_needed)
	clear_coffee_current()


func has_active_order() -> bool:
	return not coffee_needed.is_empty()


func is_order_correct() -> bool:
	if coffee_needed.is_empty() or coffee_current.is_empty():
		return false
	return coffee_needed == coffee_current


func get_sprite_texture(recipe_key: String) -> Texture2D:
	return item_sprites.get(recipe_key, null)


func _rebuild_current_coffee() -> void:
	if _base_coffee.is_empty():
		return

	var new_value: String = _base_coffee
	if not _topping.is_empty():
		new_value = "%s-%s" % [_base_coffee, _topping]

	if coffee_current == new_value:
		return

	coffee_current = new_value
	current_coffee_updated.emit(coffee_current)
