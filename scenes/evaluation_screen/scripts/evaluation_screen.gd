class_name EvaluationScreen
extends Control

@onready var evaluation_row: HBoxContainer = %EvaluationRow
@onready var next_button: Button = %NextButton
@onready var arrow: TextureRect = %Arrow
@onready var plus_sign: TextureRect = %PlusSign
@onready var meal_part: TextureRect = %MealPart


const TRANSLATE_PROGRESS_UI = preload("uid://c41yp102g43tt")
const TEMP_RAW = preload("uid://bieffa3lx77w1")


func _ready() -> void:
	self.hide()

# compares what the alien ordered with the served meal
func evaluate_order(food_order : RecipeBook, prepared_meal : RecipeBook) -> void:
	print("----Evaluating Order---")
	print("Alien Order: ", food_order.recipes)
	print("Prepared Meal: ", prepared_meal.recipes)
	
	var bonus_tip : int = 0 # How much extra you'll get for correct meal parts
	
	prepared_meal = remove_burger_buns(prepared_meal)
	
	
	for food in range(0, food_order.recipes.size()):
		
		var main_ingredient : Ingredient = food_order.recipes[food].get_main_ingredient()
		var meal_recipe : Recipe = prepared_meal.get_recipe_by_ingredient(main_ingredient)
		
		#clear old ui stuff
		for child in evaluation_row.get_children():
			if child.is_in_group("translateprogressui"):
				child.queue_free()
		
		meal_part.texture = meal_recipe.translated_name
		self.show()
		
		if food_order.recipes[food] == meal_recipe:
			print("The order asked for ", food_order.recipes[food].translated_name, " and the meal has that, so you get a bonus of $", meal_recipe.money)
			meal_recipe.learn_ingredients(food_order.recipes[food])
			bonus_tip += meal_recipe.money
			if food == prepared_meal.recipes.find(meal_recipe):
				print("...and it's in the correct position! An additional bonus of $", meal_recipe.money)
				bonus_tip += meal_recipe.money
		elif meal_recipe != null:
			print("The order asked for ", food_order.recipes[food].translated_name, " and the meal has ", meal_recipe.translated_name, " which includes ", main_ingredient.name)
			meal_recipe.learn_ingredients(food_order.recipes[food])
		else:
			print("The order asked for ", food_order.recipes[food].translated_name, " but there is no food in the meal using ", main_ingredient.translated_name, " so deducted $", food_order.recipes[food].money)
			bonus_tip = clampi(bonus_tip - food_order.recipes[food].money, 0, bonus_tip)
		
		## Might need to pull this out in its own thing
		for ingredient in food_order.recipes[food].ingredients:
			var alien_ingredient_info : TranslationInfo = ingredient.get_alien_ingredient_info(DayPlanner.current_alien.alien_race)
			var alien_translate_progress : TranslationProgressUI = TRANSLATE_PROGRESS_UI.instantiate()
			
			#adding and moving to just before the plus sign or arrow
			var new_index : int
			evaluation_row.add_child(alien_translate_progress)
			if food_order.recipes[food].ingredients.find(ingredient) == 0:
				new_index = plus_sign.get_index()
			else:
				new_index = arrow.get_index()
			evaluation_row.move_child(alien_translate_progress, new_index)
			
			
			alien_translate_progress.alien_word.texture = alien_ingredient_info.alien_word
			alien_translate_progress.progress_bar.value = alien_ingredient_info.percent_learned
			
			alien_translate_progress.flag_check_or_x(meal_recipe.ingredients.has(ingredient))
			
			# if the food is raw, add a "fake raw prep" symbol
			if food_order.recipes[food].ingredients.size() == 1:
				var raw_food_symbol : TranslationProgressUI = TRANSLATE_PROGRESS_UI.instantiate()
				evaluation_row.add_child(raw_food_symbol)
				raw_food_symbol.alien_word.texture = TEMP_RAW
				raw_food_symbol.ui_wrapper.custom_minimum_size = Vector2(100,100)
				raw_food_symbol.progress_bar.hide()
				evaluation_row.move_child(raw_food_symbol, arrow.get_index())
				
				
				raw_food_symbol.flag_check_or_x(meal_recipe.ingredients.size() == 1)
				
				#no_cook.show()
		
		await next_button.pressed
	
	self.hide()
	print("total bonus tip of $", bonus_tip)
	Global.update_money(bonus_tip)

#strips out the burger buns from the meal for evaluation purposes
func remove_burger_buns(prepared_meal : RecipeBook) -> RecipeBook:
	for food : Recipe in prepared_meal.recipes:
		if food.type == Recipe.Type.MEAL_TYPE:
			prepared_meal.recipes.erase(food)
	
	return prepared_meal
