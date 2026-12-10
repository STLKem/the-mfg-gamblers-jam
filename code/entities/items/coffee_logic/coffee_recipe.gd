class_name CoffeeRecipe
extends RefCounted

'''
NOTE: THE STRING FORMAT OF CoffeeRecipe IS:
	TEMPERATURE-BASE-TOPPING

PLEASE ENSURE THAT IT IS PASSED AROUND THAT WAY BETWEEN MODULES
'''


## CONSTS
const SEPERATOR: String = "-"
const TEMP: Array[String] = ["cold", "room", "hot"]
const BASE_COFFEE: Array[String] = ["espresso", "latte", "cappuccino", "americano", "mocha"] #eggnog?
const TOPPING: Array[String] = ["caramel", "chocolate", "vanilla", "cinnamon"] #nutmeg?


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

	return recipe