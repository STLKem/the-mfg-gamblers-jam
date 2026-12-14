class_name OrderBoard
extends Node3D

@onready var _label: RichTextLabel = $SubViewport/RichTextLabel
@onready var _sprite: Sprite3D = $Sprite3D
@onready var _sub_viewport: SubViewport = $SubViewport

# colours for the order text, one colour per kind of word instead of recipe colors, should be readable on black
const CAFE_TYPE_COLOR := Color("FFD401")   # yellow
const INGREDIENT_COLOR := Color("2CBAFE")  # blue
const TOPPING_COLOR := Color("F71745")     # red



func _ready() -> void:
	if _sprite != null and _sub_viewport != null:
		_sprite.texture = _sub_viewport.get_texture()
	OrderManager.order_changed.connect(_on_order_changed)
	_update_label(OrderManager.get_order_key())


func _on_order_changed(new_coffee: String) -> void:
	print("LOGGING order_board.gd: new_coffee ", new_coffee)
	_update_label(new_coffee)


func _update_label(recipe: String) -> void:
	if recipe.is_empty():
		_label.text = ""
		return

	var coffee_base: PackedStringArray = []
	var toppings: PackedStringArray = []
	var ingredients: PackedStringArray = []

	for id: String in recipe.split(CoffeeRecipe.SEPERATOR, false):
		var display_name: String = NPCManager.SPOKEN_NAMES.get(id, id.replace("_", " "))

		if id in CoffeeRecipe.TEMP or id in CoffeeRecipe.BASE:
			coffee_base.append(_colored(display_name, CAFE_TYPE_COLOR))

		elif _is_topping(id):
			toppings.append(_colored(display_name, TOPPING_COLOR))

		else:
			ingredients.append(_colored(display_name, INGREDIENT_COLOR))

	var lines: PackedStringArray = []
	lines.append("- a " + " ".join(coffee_base))

	if not ingredients.is_empty():
		lines.append("- with " + "\n- and ".join(ingredients))
	
	if not toppings.is_empty():
		lines.append("- " + " ".join(toppings) + " on top")
	
	_label.text = "\n".join(lines)


# richtext (or whatever it's called i dont remember) format to handle string color
func _colored(text: String, color: Color) -> String:
	return "[color=#%s]%s[/color]" % [color.to_html(false), text]


func _is_topping(id: String) -> bool:
	for period_toppings: Array in CoffeeRecipe.TOPPINGS.values():
		if id in period_toppings:
			return true
	return false
