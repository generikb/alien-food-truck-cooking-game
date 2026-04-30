class_name Alien
extends Node

@export var pantry_component : PantryComponent

@onready var alien_order: HFlowContainer = %AlienOrder
@onready var alien_image: TextureRect = $AlienImage
@onready var panel_container: PanelContainer = $AlienImage/PanelContainer


var alien_menu : RecipeBook # a list of all recipes that can be made based on what ingredients are available
var food_order : RecipeBook # a list of foods (recipes) that the alien wants.
var food_order_label_text : String

signal food_order_requested


func setup_alien() -> void:
	alien_image.texture = DayPlanner.current_alien.image
	panel_container.hide()
	alien_menu = pantry_component.build_recipe_book()
	print("alien race is: ", Global.ALIEN_RACE.find_key(DayPlanner.current_alien.alien_race))

func move_alien(new_position: Vector2) -> void:
	var tween = create_tween()
	tween.tween_property(alien_image, "position", new_position, 2)
	await tween.finished

# this will eventually have to be more dynamic based on level/difficulty/etc
# will also have to figure out how to prevent duplicate main ingredients (no two carrots, for example)
func generate_order() -> void:
	food_order = RecipeBook.new()
	
	# select random ingredients and shuffles them up
	var meat_item : Recipe = alien_menu.get_random_recipe_by_type(Recipe.Type.MEATS)
	add_item_to_order(meat_item)
	var topping_item : Recipe = alien_menu.get_random_recipe_by_type(Recipe.Type.TOPPINGS)
	add_item_to_order(topping_item)
	food_order.recipes.shuffle()
	
	# select random meal type and place it at top of alien's food order
	#var meal_type_item : Recipe = alien_menu.get_random_recipe_by_type(Recipe.Type.MEAL_TYPE)
	#food_order.recipes.push_front(meal_type_item)
	
	display_order(food_order)
	food_order_requested.emit()

# adds selected recipe to alien's order
func add_item_to_order(selected_item : Recipe) -> void:
	
	food_order.recipes.append(selected_item)


## compares what the alien ordered with the served meal
#func evaluate_order(meal : RecipeBook) -> void:
	#print("----Evaluating Order---")
	#print("Alien Order: ", food_order.recipes)
	#print("Prepared Meal: ", meal.recipes)
	#
	#var bonus_tip : int = 0 # How much extra you'll get for correct meal parts
	#
	#meal = remove_burger_buns(meal)
	#
	#for food in range(0, food_order.recipes.size()):
		#
		#var main_ingredient : Ingredient = food_order.recipes[food].get_main_ingredient()
		#var meal_recipe : Recipe = meal.get_recipe_by_ingredient(main_ingredient)
		#
		#if food_order.recipes[food] == meal_recipe:
			#print("The order asked for ", food_order.recipes[food].translated_name, " and the meal has that, so you get a bonus of $", meal_recipe.money)
			#meal_recipe.learn_ingredients(food_order.recipes[food])
			#bonus_tip += meal_recipe.money
			#if food > 0 and food == meal.recipes.find(meal_recipe):
				#print("...and it's in the correct position! An additional bonus of $", meal_recipe.money)
				#bonus_tip += meal_recipe.money
		#elif meal_recipe != null:
			#print("The order asked for ", food_order.recipes[food].translated_name, " and the meal has ", meal_recipe.translated_name, " which includes ", main_ingredient.name)
			#meal_recipe.learn_ingredients(food_order.recipes[food])
		#else:
			#print("The order asked for ", food_order.recipes[food].translated_name, " but there is no food in the meal using ", main_ingredient.translated_name, " so deducted $", food_order.recipes[food].money)
			#bonus_tip = clampi(bonus_tip - food_order.recipes[food].money, 0, bonus_tip)
	#print("total bonus tip of $", bonus_tip)
	#Global.update_money(bonus_tip)
#
##strips out the burger buns from the meal for evaluation purposes
#func remove_burger_buns(meal : RecipeBook) -> RecipeBook:
	#for food : Recipe in meal.recipes:
		#if food.type == Recipe.Type.MEAL_TYPE:
			#meal.recipes.erase(food)
	#
	#return meal

# takes the current food order and returns the currently known translation for it
func display_order(new_food_order : RecipeBook) -> void:
	panel_container.show()
	#do this cleaner later
	for child in alien_order.get_children():
		child.queue_free()
	
	for food : Recipe in new_food_order.recipes:
		var all_words_known : bool = true
		var food_names : Array[AtlasTexture] = []
		
		# goes through each ingredient in recipe and updates the name if player learned the translated name
		for ingredient : Ingredient in food.ingredients:
			var alien_ingredient_info = ingredient.get_alien_ingredient_info(DayPlanner.current_alien.alien_race)
			if alien_ingredient_info.percent_learned == 100:
				food_names.append(ingredient.translated_name)
			else:
				food_names.append(alien_ingredient_info.alien_word)
				all_words_known = false
		
		# if player knows all the words in a recipe, give the recipe-specific translation (i.e. Grilled Fish instead of Fish Grill)
		if all_words_known:
			food_names.clear()
			food_names.append(food.translated_name)
		
		# adds the word to the alien speech bubble (with a little jiggle)
		for name in food_names:
			var fake_parent := Container.new() #needed to allow for rotation to work
			var name_word := TextureRect.new()
			name_word.texture = name
			alien_order.add_child(fake_parent)
			fake_parent.custom_minimum_size = Vector2(250,100)
			fake_parent.add_child(name_word)
			name_word.pivot_offset_ratio = Vector2(0.5,0.5)
			name_word.rotation_degrees = randf_range(-10, 10)
			await get_tree().create_timer(0.5).timeout
	
	return
