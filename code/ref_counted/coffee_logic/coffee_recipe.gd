class_name CoffeeRecipe
extends RefCounted

'''
NOTE: THE STRING FORMAT OF CoffeeRecipe IS:
	TEMP-BASE-MILK-TOPPING

PLEASE ENSURE THAT IT IS PASSED AROUND THAT WAY BETWEEN MODULES
'''

############################################################################
## CONSTS
############################################################################
const PLAIN_CHANCE := 0.4
const SEPERATOR: String = "-"

const TEMP: Array[String] = ["cold", "room", "hot"]
const BASE: Array[String] = ["lungo", "americano", "doppio", "espresso", "macchiato", "ristretto"] 
const MILK: Array[String] = ["cow", "oat", "soy", "eggnog", "glimglam", "fleeble", "snarfbeast", "future_eggnog"] #note: subject to change
const TOPPING: Array[String] = ["caramel", "chocolate", "vanilla", "cinnamon", ]# "nutmeg"]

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

#Debug since milk doesn't exist on main yet
#TODO: set milk enabled when that's added
const MILK_ENABLED: bool = false

############################################################################
## GLOBALS
############################################################################

# please don't access these directly, use helper funcs
var _temp: String = ""
var _base: String = ""
var _milk: String = ""
var _topping: String = ""

############################################################################
## REGULAR FUNCS
############################################################################

# self-explanatory
func _init(p_temp: String = "", 
		   p_base: String = "", 
		   p_milk: String = "", 
		   p_topping: String = "") -> void:
	
	_temp = p_temp
	_base = p_base
	_milk = p_milk
	_topping = p_topping

# check if passed in coffee is valid recipe
func is_valid() -> bool:
	if _temp not in TEMP or _base not in BASE:
		return false
	if not _milk.is_empty() and (not MILK_ENABLED and _milk not in MILK):
		return false
	if not _topping.is_empty() and _topping not in TOPPING:
		return false
	return true

# converts current CoffeeRecipe object into its string counterpart, what is used for passing between signals and modules
# this function assumes proper format
func to_key() -> String:
	if _temp.is_empty() or _base.is_empty():
		return ""
	var parts: PackedStringArray = [_temp, _base]
	if not _milk.is_empty():
		parts.append(_milk)
	if not _topping.is_empty():
		parts.append(_topping)
	return SEPERATOR.join(parts)

func matches(other_recipe: CoffeeRecipe) -> bool:
	return other_recipe != null and to_key() == other_recipe.to_key()

# takes a CoffeeRecipe object and converts it to a string for normal speech
func to_speech() -> String:
	var text := "%s %s" % [_spoken(_temp), _spoken(_base)]
	var extras: PackedStringArray = []
	if not _milk.is_empty():
		extras.append(_spoken(_milk))
	if not extras.is_empty():
		text += " with " + " and ".join(extras)
	if not _topping.is_empty():
		text += ", topped with " + _spoken(_topping)
	return text


############################################################################
## STATIC FUNCS
############################################################################

# builds recipe from key
static func recipe_from_key(key: String) -> CoffeeRecipe:
	var recipe := CoffeeRecipe.new()
	for part in key.split(SEPERATOR, false):
		var ingredient := part.strip_edges().to_lower()
		if ingredient in TEMP:
			recipe._temp = ingredient
		elif ingredient in BASE:
			recipe._base = ingredient
		elif ingredient in MILK:
			recipe._milk = ingredient
		elif ingredient in TOPPING:
			recipe._topping = ingredient
		else:
			push_warning("CoffeeRecipe: unknown ingredient passed when trying to create recipe in recipe_from_key function\n%s in %s" 
			% [ingredient, key]) 
	return recipe


# generate a random coffee recipe
static func gen_random_recipe() -> CoffeeRecipe:
	var recipe := CoffeeRecipe.new(TEMP.pick_random(), BASE.pick_random(), "", "")
	if  MILK_ENABLED and (randf() >= PLAIN_CHANCE):
		recipe._milk = MILK.pick_random()
	if randf() >= PLAIN_CHANCE:
		recipe._topping = TOPPING.pick_random()
	return recipe


static func _spoken(id: String) -> String:
	return SPOKEN_NAMES.get(id, id.replace("_", " "))
