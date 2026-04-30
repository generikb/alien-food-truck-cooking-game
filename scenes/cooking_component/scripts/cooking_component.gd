class_name CookingComponent
extends Node

@export var pantry_component : PantryComponent
@onready var meal : RecipeBook

signal meal_updated

func _ready() -> void:
	Events.burger_layer_added.connect(add_to_meal)
	Events.burger_layer_removed.connect(remove_from_meal)


func create_new_meal() -> void:
	meal = RecipeBook.new()
	print("new meal created")


func add_to_meal(food : Recipe) -> void:
	print("we're adding ",food.translated_name," to the meal")
	meal.recipes.append(food)
	meal_updated.emit(meal)


func remove_from_meal() -> void:
	meal.recipes.remove_at(-1)
	meal_updated.emit(meal)


func cook_food(raw_food : Recipe, cooking_method : Ingredient) -> Recipe:
	var required_ingredients : Array[Ingredient]= [cooking_method]
	for ingredient in raw_food.ingredients:
		required_ingredients.append(ingredient)
	
	var valid_recipes : Array[Recipe] = []
	for cooked_food : Recipe in pantry_component.alien_menu.recipes:
		if required_ingredients.all(func(ingredient): return ingredient in cooked_food.ingredients):
			valid_recipes.append(cooked_food)
	
	print(valid_recipes)
	
	return valid_recipes[0]
	
