class_name CoffeeRecipe
extends RefCounted

@warning_ignore("standalone_expression")
"""
NOTE: Display key format (to_key) is:
	TEMP-BASE-TOPPING-INGREDIENT[-INGREDIENT...]
	with ingredients sorted for stability.

Matching uses structured fields, not the key string.
TEMP/BASE are shared; toppings and ingredients are era-specific.
"""

############################################################################
## CONSTS
############################################################################
const SEPERATOR: String = "-"

const TEMP: Array[String] = ["cold", "room", "hot"]
const BASE: Array[String] = ["lungo", "americano", "doppio", "espresso", "macchiato", "ristretto"]
const INGREDIENT_60S: Array[String] = [
	"chocolate",
	"milk",
	"sugar",
	"almond",
	"nutmeg",
]

const INGREDIENT_FUTURE: Array[String] = [
	"philippe_hot_water",
	"concrete",
	"sulfuric_acid",
	"gunpowder",
	"motor_oil",
	"uranium_powder",
	"anti_matter",
	"classified_meat",
	"diesel",
	"matcha",
	"pure_caffeine",
	"blood",
]

const INGREDIENTS: Dictionary[GlobalConstants.TimePeriod, Array] = {
	GlobalConstants.TimePeriod.SIXTY_S: INGREDIENT_60S,
	GlobalConstants.TimePeriod.FUTURE: INGREDIENT_FUTURE
}

const TOPPING_60S: Array[String] = [
	"cinnamon",
	"marshmallow",
	"cookies",
	"cream",
]

const TOPPING_FUTURE: Array[String] = [
	"gear",
	"tentacle",
	"literal_fire",
	"human_eyes",
	"space_time_fabric",
]

const TOPPINGS: Dictionary[GlobalConstants.TimePeriod, Array] = {
	GlobalConstants.TimePeriod.SIXTY_S: TOPPING_60S,
	GlobalConstants.TimePeriod.FUTURE: TOPPING_FUTURE,
}

############################################################################
## CONST REFERENCE DICTS
############################################################################

const COLORS: Dictionary[String, Color] = {
	# temperatures
	"cold": Color(0.2, 0.7, 0.9),
	"room": Color(0.9, 0.6, 0.3),
	"hot": Color(0.9, 0.2, 0.3),
	# bases
	"lungo": Color(0.6, 0.9, 0.8),
	"americano": Color(0.9, 0.8, 0.1),
	"doppio": Color(1.0, 0.9, 0.8),
	"espresso": Color(0.3, 0.2, 0.1),
	"macchiato": Color(1.0, 0.7, 0.8),
	"ristretto": Color(0.1, 0.3, 0.9),
	# ingredients 60s
	"chocolate": Color(0.35, 0.18, 0.08),
	"milk": Color(0.85, 0.9, 1.0),
	"sugar": Color(0.9, 0.9, 0.8),
	"almond": Color(0.9, 0.6, 0.3),
	"nutmeg": Color(0.8, 0.5, 0.4),
	# ingredients future
	"philippe_hot_water": Color(0.196, 0.6, 0.933, 1.0),
	"concrete": Color(0.5, 0.6, 0.6),
	"sulfuric_acid": Color(1.0, 0.8, 0.5),
	"gunpowder": Color(0.7, 0.6, 0.6),
	"motor_oil": Color(0.15, 0.1, 0.1),
	"uranium_powder": Color(0.5, 1.0, 0.5),
	"anti_matter": Color(0.2, 0.1, 0.4),
	"classified_meat": Color(0.7, 0.1, 0.3),
	"diesel": Color(1.0, 0.8, 0.3),
	"matcha": Color(0.1, 0.4, 0.1),
	"pure_caffeine": Color(0.4, 0.7, 1.0),
	"blood": Color(0.6, 0.1, 0.1),
	# toppings 60s
	"cinnamon": Color(0.65, 0.3, 0.15),
	"marshmallow": Color(0.95, 0.78, 0.775),
	"cookies": Color(0.533, 0.29, 0.2, 1.0),
	"cream": Color(1.0, 0.8, 0.6),
	# toppings future
	"gear": Color(0.6, 0.6, 0.5),
	"tentacle": Color(0.5, 0.5, 0.9),
	"literal_fire": Color(0.9, 0.45, 0.0, 1.0),
	"human_eyes": Color(0.85, 0.9, 1.0),
	"space_time_fabric": Color(0.2, 0.1, 0.7),
}


############################################################################
## GLOBALS
############################################################################

# please don't access these directly, use helper funcs
var _temp: String = ""
var _base: String = ""
var _topping: String = ""
var _ingredients: Array[String] = []

############################################################################
## REGULAR FUNCS
############################################################################

func _init(
		p_temp: String = "",
		p_base: String = "",
		p_topping: String = "",
		p_ingredients: Array[String] = []
) -> void:
	_temp = p_temp
	_base = p_base
	_topping = p_topping
	_ingredients = p_ingredients.duplicate()


func get_temp() -> String:
	return _temp


func get_base() -> String:
	return _base


func get_topping() -> String:
	return _topping


func get_ingredients() -> Array[String]:
	return _ingredients.duplicate()


# Display/debug key only — not used for order matching.
func to_key() -> String:
	if _temp.is_empty() or _base.is_empty():
		return ""
	var parts: PackedStringArray = [_temp, _base]
	if not _topping.is_empty():
		parts.append(_topping)
	var sorted_ingredients := _ingredients.duplicate()
	sorted_ingredients.sort()
	for item in sorted_ingredients:
		if not item.is_empty():
			parts.append(item)
	return SEPERATOR.join(parts)


func matches(other_recipe: CoffeeRecipe) -> bool:
	if other_recipe == null:
		return false
	if _temp != other_recipe._temp:
		return false
	if _base != other_recipe._base:
		return false
	if _topping != other_recipe._topping:
		return false
	return _ingredients_match(other_recipe._ingredients)

############################################################################
## STATIC FUNCS
############################################################################

static func recipe_from_parts(
		temp: String,
		base: String,
		topping: String,
		ingredients: Array[String]
) -> CoffeeRecipe:
	return CoffeeRecipe.new(temp, base, topping, ingredients)


static func ingredients_for(time_period: GlobalConstants.TimePeriod) -> Array[String]:
	return INGREDIENTS.get(time_period, INGREDIENT_60S)


static func toppings_for(time_period: GlobalConstants.TimePeriod) -> Array[String]:
	return TOPPINGS.get(time_period, TOPPING_60S)


# Random recipe from shared TEMP/BASE + era-specific topping/ingredients.
static func gen_random_recipe(time_period: GlobalConstants.TimePeriod) -> CoffeeRecipe:
	var toppings: Array[String] = toppings_for(time_period)
	var ingredients: Array[String] = ingredients_for(time_period)
	var count: int = 3 if time_period == GlobalConstants.TimePeriod.FUTURE else 2
	return CoffeeRecipe.new(
		TEMP.pick_random(),
		BASE.pick_random(),
		toppings.pick_random(),
		_pick_unique(ingredients, count)
	)


static func _pick_unique(pool: Array[String], count: int) -> Array[String]:
	var shuffled := pool.duplicate()
	shuffled.shuffle()
	var result: Array[String] = []
	for i in range(mini(count, shuffled.size())):
		result.append(shuffled[i])
	return result


func _ingredients_match(other: Array[String]) -> bool:
	if _ingredients.size() != other.size():
		return false
	var counts: Dictionary = {}
	for item in _ingredients:
		counts[item] = int(counts.get(item, 0)) + 1
	for item in other:
		if not counts.has(item):
			return false
		counts[item] = int(counts[item]) - 1
		if int(counts[item]) < 0:
			return false
	return true


static func color_of(id: String) -> Color:
	return COLORS.get(id, Color(0.5, 0.5, 0.5))
