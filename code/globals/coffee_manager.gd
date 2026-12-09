extends Node

signal coffee_changed(new_coffee: String)
signal current_coffee_updated(new_current: String)

@export var item_sprites: Dictionary[String, Texture2D] = {}

var coffee_needed: String = ""
var coffee_current: String = ""

var _temp: String = ""
var _base_coffee: String = ""
var _topping: String = ""


func set_coffee_needed(coffee_new: String) -> void:
	if coffee_needed == coffee_new:
		return
	coffee_needed = coffee_new
	coffee_changed.emit(coffee_needed)


func set_temp(temp_new: String) -> void:
	if temp_new.is_empty():
		return
	_temp = temp_new
	_rebuild_current_coffee()


func add_coffee(coffee_new: String) -> void:
	if coffee_new.is_empty():
		return
	_base_coffee = coffee_new
	_rebuild_current_coffee()


func add_topping(topping_new: String) -> void:
	if topping_new.is_empty() or _base_coffee.is_empty() or _temp.is_empty():
		return
	_topping = topping_new
	_rebuild_current_coffee()


func set_from_cup(temp: String, base: String, topping: String = "") -> void:
	_temp = temp
	_base_coffee = base
	_topping = topping
	_rebuild_current_coffee()


func remove_topping() -> void:
	if _topping.is_empty():
		return
	_topping = ""
	_rebuild_current_coffee()


func clear_coffee_current() -> void:
	_temp = ""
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


func recipe_from_parts(temp: String, base: String, topping: String = "") -> String:
	if temp.is_empty() or base.is_empty():
		return ""
	if topping.is_empty():
		return "%s-%s" % [temp, base]
	return "%s-%s-%s" % [temp, base, topping]


func _rebuild_current_coffee() -> void:
	var new_value := recipe_from_parts(_temp, _base_coffee, _topping)
	if coffee_current == new_value:
		return
	coffee_current = new_value
	current_coffee_updated.emit(coffee_current)
