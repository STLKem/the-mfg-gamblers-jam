class_name RecipeIngredient
extends Resource

# i made this incase we'd use the quantity, cuz i was thinkin right
# if the resource defined its own quantity, then it would be hard coded wouldnt it
# well thast how it woudl work in unityscriptable objects anyway
# best to have this now rather than pay the technical debt later ig

@export var ingredient: Ingredient;
@export var quantity: int;

