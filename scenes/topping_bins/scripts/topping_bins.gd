class_name ToppingBins
extends Control

@export var pantry_component : PantryComponent
@onready var bin_grid: GridContainer = $BinGrid
const TOPPING_BIN = preload("uid://bjlyo5iy313gx")
const LOCKED_TOPPINGS_CONTAINER = preload("uid://nby0lxu4wxra")


func _ready() -> void:
	load_bins()




func load_bins() -> void:
	var bin_count : int = 0
	for ingredient in pantry_component.master_recipe_book.recipes:
		if (ingredient.type == Recipe.Type.TOPPINGS and ingredient.ingredients.size() == 1):
			print("an ingredient was found!")
			var new_topping_bin : ToppingBin = TOPPING_BIN.instantiate()
			bin_grid.add_child(new_topping_bin)
			new_topping_bin.image.texture = ingredient.pantry_image
			new_topping_bin.recipe = ingredient
			bin_count += 1
	
	for i in range(bin_count, 9):
		var locked_bin = TextureRect.new()
		bin_grid.add_child(locked_bin)
		locked_bin.texture = LOCKED_TOPPINGS_CONTAINER
