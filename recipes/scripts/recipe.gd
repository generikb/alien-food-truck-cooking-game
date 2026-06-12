class_name Recipe
extends Resource

enum Type {MEAL_TYPE, MEATS, VEGGIES, TOPPINGS, SAUCES, COOKING_METHOD}

@export var name : String
@export var translated_name : AtlasTexture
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

# Returns the cooking_method for the recipe
func get_cooking_method() -> Ingredient:
	for ingredient : Ingredient in ingredients:
		if ingredient.type == Ingredient.Type.COOKING_METHOD:
			return ingredient
	return null

# Update the amount learned for each correct ingredient in a recipe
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


func get_bonus_tip() -> int:
	var full_bonus : int = 0
	for ingredient : Ingredient in ingredients:
		full_bonus += ingredient.bonus_tip
	return full_bonus
