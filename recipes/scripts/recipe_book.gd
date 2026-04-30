class_name RecipeBook
extends Resource

@export var recipes : Array[Recipe]



func get_recipe_by_ingredient(ingredient : Ingredient) -> Recipe:
	for recipe : Recipe in recipes:
		if recipe.get_main_ingredient() == ingredient:
			return recipe
	return null


func get_random_recipe_by_type(type : Recipe.Type) -> Recipe:
	# finds all recipes of a certain type and picks one randomly
	var filtered_items = recipes.filter(func(item : Recipe): return item.type == type)
	
	if filtered_items.is_empty():
		print("no items of type ", Recipe.Type.find_key(type))
		return null
	
	var selected_item : Recipe = filtered_items.pick_random()
	
	return selected_item
