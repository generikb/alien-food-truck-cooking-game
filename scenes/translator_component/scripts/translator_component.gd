class_name TranslatorComponent
extends Node

@export var master_recipe_book : RecipeBook
@export var pantry_component : PantryComponent

# creates a list of recipes from the Master Recipe Book based on available ingredients in the pantry
func build_recipe_book() -> RecipeBook:
	var alien_menu = RecipeBook.new()
	for item : Recipe in master_recipe_book.recipes:
		if item.ingredients.all(func(ingredient): return ingredient in pantry_component.ingredients):
			alien_menu.recipes.append(item)
	return alien_menu
	
	
		
