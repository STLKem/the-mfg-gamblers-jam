class_name CoffeeRecipe
extends RefCounted

'''
NOTE: THE STRING FORMAT OF CoffeeRecipe IS:
	TEMP-BASE-TOPPING

PLEASE ENSURE THAT IT IS PASSED AROUND THAT WAY BETWEEN MODULES
I DO KNOW THAT IT CAN ACCEPT IT ANY ORDER HERE, THAT IS FOR SAFETY, I CAN'T GUARANTEE ALL MODULES WILL BE AS ROBUST
'''


## CONSTS
const SEPERATOR: String = "-"
const TEMP: Array[String] = ["cold", "room_temp", "hot"]
const BASE: Array[String] = ["espresso", "latte", "cappuccino", "americano", "mocha"] #eggnog?
const TOPPING: Array[String] = ["no_topping", "caramel", "chocolate", "vanilla", "cinnamon"] #nutmeg?


## GLOBALS
var _temp: String = ""
var _base: String = ""
var _topping: String = ""


## FUNCS
# self-explanatory
func _init(p_temp: String = "", p_base: String = "", p_topping: String = "", ) -> void:
	_temp = p_temp
	_base = p_base
	_topping = p_topping

# builds recipe from key
static func recipe_from_key(key: String) -> CoffeeRecipe:
	var recipe_array := key.split(SEPERATOR, false)

	var recipe := CoffeeRecipe.new()
	recipe._temp = ''
	recipe._base = ''
	recipe._topping = ''
	for ingredient in recipe_array:
		if ingredient.to_lower() in TEMP:
			recipe._temp = ingredient
		elif ingredient.to_lower() in BASE:
			recipe._base = ingredient
		elif ingredient.to_lower() in TOPPING:
			recipe._topping = ingredient
		else:
			push_warning("CoffeeRecipe: unknown ingredient passed when trying to create recipe in recipe_from_key function\n%s in %s" 
			% [ingredient, key]) 
			
	return recipe

# static func to generate a random coffee recipe
static func gen_random_recipe() -> CoffeeRecipe:
	var recipe := CoffeeRecipe.new(TEMP.pick_random(), BASE.pick_random(), TOPPING.pick_random())
	return recipe