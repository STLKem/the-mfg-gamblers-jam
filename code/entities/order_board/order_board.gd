class_name OrderBoard
extends Node3D

@onready var _label: RichTextLabel = $SubViewport/RichTextLabel


func _ready() -> void:
	OrderManager.order_changed.connect(_on_order_changed)
	_update_label(OrderManager.get_order_key())


func _on_order_changed(new_coffee: String) -> void:
	print("LOGGING order_board.gd: new_coffee ", new_coffee)
	_update_label(new_coffee)


func _update_label(recipe: String) -> void:
	if recipe.is_empty():
		_label.text = ""
	else:
		var recipe_array: PackedStringArray = recipe.split("-", false)
		for i in range(len(recipe_array)):
			var recipe_string: String = recipe_array.get(i)
			
			# updates string to be correctly displayed
			if NPCManager.SPOKEN_NAMES.has(recipe_string):
				recipe_array.set(i, NPCManager.SPOKEN_NAMES.get(recipe_string))
			
			# updates string to add color
			if CoffeeRecipe.COLORS.has(recipe_string):
				var color:String = CoffeeRecipe.COLORS.get(recipe_string).to_html()
				recipe_array.set(i, "[color=#" + color + "]" + recipe_array.get(i) + "[/color]")
				
		
		var coffee_base: PackedStringArray = recipe_array.slice(0, 2)
		var toppings: PackedStringArray = recipe_array.slice(2, 3)
		var ingredients: PackedStringArray = recipe_array.slice(3)
		
		var base_string: String = "- a " + (" ").join(coffee_base)
		var ingredient_string: String = "- with " + ("\n- and ").join(ingredients)
		var topping_string: String = "- " + (" ").join(toppings) + " on top"
		
		_label.text = base_string + "\n" + ingredient_string + "\n" + topping_string
