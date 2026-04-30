class_name Recipe
extends Resource

enum Type {MEAL_TYPE, MEATS, VEGGIES, TOPPINGS, SAUCES, COOKING_METHOD}

@export var name : String
@export var translated_name : AtlasTexture
@export var money : int = 1
@export var type : Type
@export var ingredients : Array[Ingredient]
@export var burger_image : Texture
@export var pantry_image : Texture


# Return the main (food) ingredient of the recipe meats/veggies/etc not cooking method etc
func get_main_ingredient() -> Ingredient:
	for ingredient : Ingredient in ingredients:
		match ingredient.type:
			Ingredient.Type.MEAL_TYPE:
				return ingredient
			Ingredient.Type.MEATS:
				return ingredient
			Ingredient.Type.VEGGIES:
				return ingredient
			Ingredient.Type.TOPPINGS:
				return ingredient
			_:
				print("this shouldn't display")
				return null
	return null

func learn_ingredients(order_recipe : Recipe) -> void:
	var correct_ingredients = get_correct_ingredients(order_recipe)
	
	for correct_ingredient : Ingredient in correct_ingredients:
		correct_ingredient.learn_ingredient()


# Returns a list of ingredients in this Recipe that are also in the given Recipe (usually an order Recipe)
func get_correct_ingredients(order_recipe : Recipe) -> Array[Ingredient]:
	var correct_ingredients : Array[Ingredient] = []
	
	for order_ingredient : Ingredient in order_recipe.ingredients:
		if ingredients.has(order_ingredient):
			correct_ingredients.append(order_ingredient)
	
	return correct_ingredients
