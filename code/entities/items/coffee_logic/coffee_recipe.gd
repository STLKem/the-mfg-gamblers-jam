class_name CoffeeRecipe
extends RefCounted

'''
NOTE: THE STRING FORMAT OF CoffeeRecipe IS:
	TEMP-BASE-MILK-TOPPING-OTHER1-OTHER2-...
	THERE CAN ONLY BE 1 OF ALL THINGS EXCEPT 'OTHER', WHICH CAN HAVE ANY QUANTITY

PLEASE ENSURE THAT IT IS PASSED AROUND THAT WAY BETWEEN MODULES
I DO KNOW THAT IT CAN ACCEPT IT ANY ORDER HERE, THAT IS FOR SAFETY, I CANNOT GUARANTEE ALL MODULES WILL BE AS ROBUST
'''


## CONSTS
const SEPERATOR: String = "-"

const TEMP: Array[String] = ["cold", "room_temp", "hot"]
const BASE: Array[String] = ["espresso", "latte", "cappuccino", "americano", "mocha"] 
const MILK: Array[String] = ["cow", "oat", "soy", "eggnog", "glimglam", "fleeble", "snarfbeast", "future_eggnog"]
const TOPPING: Array[String] = ["no_topping", "caramel", "chocolate", "vanilla", "cinnamon", "nutmeg"]
# TODO: add other ingredients
const OTHER: Array[String] = ["no_other_ing", "other_ing1", "other_ing2", "other_ing3"]


## GLOBALS

# please don't access these directly, use helper funcs
var _temp: String = ""
var _base: String = ""
var _milk: String = ""
var _topping: String = ""
var _other: Array[String] = []


## "CLASS" FUNCS

# self-explanatory
func _init(p_temp: String = "", 
		   p_base: String = "", 
		   p_milk: String = "", 
		   p_topping: String = "", 
		   p_other:Array[String] = []) -> void:
	
	_temp = p_temp
	_base = p_base
	_milk = p_milk
	_topping = p_topping
	_other = p_other


## STATIC FUNCS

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
	
	if recipe._topping == '':
		recipe._topping = "no_topping"
	return recipe


# generate a random coffee recipe
static func gen_random_recipe() -> CoffeeRecipe:
	var recipe := CoffeeRecipe.new(TEMP.pick_random(), BASE.pick_random(), TOPPING.pick_random())
	return recipe


# check if passed in coffee is valid recipe
static func is_valid(recipe: CoffeeRecipe) -> bool:
	return (recipe._temp in TEMP) and (recipe._base in BASE) and (recipe._topping in TOPPING)


# takes a CoffeeRecipe object and converts it to a string for normal speech
static func to_speech(recipe: CoffeeRecipe) -> String:
	var recipe_dict: Dictionary = {
		"temp" : "",
		"base" : "",
		"milk" : "",
		"topping" : "",
		"other" : [""]
	}
	var ret_str: String = ""

	# a bunch of matches to handle splitting
	match recipe._temp:
		"cold":
			recipe_dict["temp"] = "cold"
		"room_temp":
			recipe_dict["temp"] = "room temperature"
		"hot":
			recipe_dict["temp"] = "hot"	
		_:
			recipe_dict["temp"] = ""
	
	match recipe._base:
		"espresso":
			recipe_dict["base"] = "espresso"	
		"latte":
			recipe_dict["base"] = "latte"	
		"cappuccino":
			recipe_dict["base"] = "cappuccino"	
		"americano":
			recipe_dict["base"] = "americano"	
		"mocha":
			recipe_dict["base"] = "mocha"
		_:
			recipe_dict["base"] = ""
	
	match recipe._milk:
		"cow":
			recipe_dict["milk"] = "regular milk"
		"oat":
			recipe_dict["milk"] = "oat milk"
		"soy":
			recipe_dict["milk"] = "soy milk"
		"eggnog":
			recipe_dict["milk"] = "eggnog"
		"glimglam":
			recipe_dict["milk"] = "glimglam milk"
		"fleeble":
			recipe_dict["milk"] = "fleeble milk"
		"snarfbeast":
			recipe_dict["milk"] = "snarfbeast milk"
		"future_eggnog":
			recipe_dict["milk"] = "future_eggnog"
		_:
			recipe_dict["milk"] = ""
	
	match recipe._topping:
		"no_topping":
			recipe_dict["topping"] = ""
		"caramel":
			recipe_dict["topping"] = "caramel"
		"chocolate":
			recipe_dict["topping"] = "chocolate"
		"vanilla":
			recipe_dict["topping"] = "vanilla"
		"cinnamon":
			recipe_dict["topping"] = "cinnamon"
		"nutmeg":
			recipe_dict["topping"] = "nutmeg"
		_:
			recipe_dict["topping"] = ""

	# TODO: Add real ingredients
	for ing in recipe._other:
		match ing:
			"no_other_ing":
				recipe_dict["other"] = []
			"other_ing1":
				recipe_dict["other"].append("ing1")
			"other_ing2":
				recipe_dict["other"].append("ing2")
			"other_ing3":
				recipe_dict["other"].append("ing3")
	
	#complete str
	
	# Has everything except 'topping' AND 'other ingredients
	if recipe_dict["other"].is_empty() and recipe_dict["topping"].is_empty():
		ret_str = "%s %s with %s" % [recipe_dict["temp"], recipe_dict["base"], recipe_dict["milk"]]
		
	# Has everything except 'other ingredients'
	elif recipe_dict["other"].is_empty() and not recipe_dict["topping"].is_empty():
		ret_str = "%s %s with %s, topped with %s" % [recipe_dict["temp"], recipe_dict["base"], recipe_dict["milk"], recipe_dict["topping"]]
	
	# Has everything except 'topping'
	elif not recipe_dict["other"].is_empty() and recipe_dict["topping"].is_empty():
		ret_str = "%s %s with %s and %s" % [recipe_dict["temp"], recipe_dict["base"], recipe_dict["milk"], " ".join(recipe_dict["other"])]
	
	# Has everything
	else:
		ret_str = "%s %s with %s and %s, topped with %s" % [recipe_dict["temp"], recipe_dict["base"], recipe_dict["milk"], " ".join(recipe_dict["other"]), recipe_dict["topping"]]
	
	#finally return after that monster
	return ret_str


# converts current CoffeeRecipe object into its string counterpart, what is used for passing between signals and modules
# this function assumes proper format
static func to_key(recipe: CoffeeRecipe) -> String:
	if recipe._temp.is_empty() or recipe._base.is_empty():
		return ""

	return ""