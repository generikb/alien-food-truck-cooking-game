class_name PantryComponent
extends Node

@export var pantry : Array[Ingredient]
@export var master_recipe_book : RecipeBook

var alien_menu : RecipeBook

# creates a list of recipes from the Master Recipe Book based on available ingredients in the pantry
func build_recipe_book() -> RecipeBook:
	#var alien_menu = RecipeBook.new()
	alien_menu = RecipeBook.new()
	for item : Recipe in master_recipe_book.recipes:
		if item.ingredients.all(func(ingredient): return ingredient in pantry):
			alien_menu.recipes.append(item)
	return alien_menu

func add_ingredient(ingredient : Ingredient) -> void:
	pantry.append(ingredient)
