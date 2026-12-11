class_name CoffeeRecipe
extends RefCounted

"""
NOTE: Display key format (to_key) is:
	TEMP-BASE-TOPPING-INGREDIENT[-INGREDIENT...]
	with ingredients sorted for stability.

Matching uses structured fields, not the key string.
"""

############################################################################
## CONSTS
############################################################################
const SEPERATOR: String = "-"

const TEMP: Array[String] = ["cold", "room", "hot"]
const BASE: Array[String] = ["lungo", "americano", "doppio", "espresso", "macchiato", "ristretto"]
const INGREDIENT: Array[String] = ["cow", "oat", "soy", "eggnog", "glimglam", "fleeble", "snarfbeast", "future_eggnog"] #note: subject to change
const TOPPING: Array[String] = ["caramel", "chocolate", "vanilla", "cinnamon"] # "nutmeg"]

############################################################################
## CONST REFERENCE DICTS
############################################################################

## Spoken forms for ids that don't read naturally. Anything else uses its id.
const SPOKEN_NAMES: Dictionary[String, String] = {
	"room": "room temperature",
	"cow": "regular milk",
	"oat": "oat milk",
	"soy": "soy milk",
	"glimglam": "glimglam milk",
	"fleeble": "fleeble milk",
	"snarfbeast": "snarfbeast milk",
	"future_eggnog": "future eggnog",
}

const COLORS: Dictionary[String, Color] = {
	"caramel": Color(0.78, 0.48, 0.16),
	"chocolate": Color(0.35, 0.18, 0.08),
	"vanilla": Color(0.95, 0.9, 0.7),
	"cinnamon": Color(0.65, 0.3, 0.15),
	"cow": Color(1.0, 1.0, 1.0),
	"oat": Color(0.85, 0.75, 0.55),
	# TODO: add more later once we actually have the ingredietns in. I believe 
	# There's also color stuff in a bunch of other files, so try and cut those down and put them in here if u see them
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


func is_valid() -> bool:
	if _temp not in TEMP or _base not in BASE:
		return false
	if _topping.is_empty() or _topping not in TOPPING:
		return false
	if _ingredients.is_empty():
		return false
	var seen: Dictionary = {}
	for item in _ingredients:
		if item not in INGREDIENT:
			return false
		if seen.has(item):
			return false
		seen[item] = true
	return true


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


func to_speech() -> String:
	var text := "%s %s" % [_spoken(_temp), _spoken(_base)]
	if not _ingredients.is_empty():
		var spoken_ingredients: PackedStringArray = []
		for item in _ingredients:
			spoken_ingredients.append(_spoken(item))
		text += " with " + " and ".join(spoken_ingredients)
	if not _topping.is_empty():
		text += ", topped with " + _spoken(_topping)
	return text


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


# generate a random coffee recipe with exactly ingredient_count unique ingredients
static func gen_random_recipe(ingredient_count: int) -> CoffeeRecipe:
	var picked := _pick_unique(INGREDIENT, ingredient_count)
	return CoffeeRecipe.new(
		TEMP.pick_random(),
		BASE.pick_random(),
		TOPPING.pick_random(),
		picked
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


static func _spoken(id: String) -> String:
	return SPOKEN_NAMES.get(id, id.replace("_", " "))

static func color_of(id: String) -> Color:
	return COLORS.get(id, Color(0.5, 0.5, 0.5))
