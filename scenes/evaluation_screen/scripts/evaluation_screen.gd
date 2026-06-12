class_name EvaluationScreen
extends Control

@export var alien : Alien
@export var alien_end : Marker2D
@export var prepared_burger : Burger # this is so I can clear it afterwards...but surely I can do this cleaner
@export var tip_jar : TipJar


@onready var burger_layers: VBoxContainer = %BurgerLayers
@onready var next_customer_button: Button = %NextCustomerButton


const TEMP_RAW = preload("uid://bieffa3lx77w1")
const TEMP_X = preload("uid://bcqk2nqp3568p")
const TEMP_CHECK = preload("uid://dbavbjb1o4or6")
const EVALUATION_SEGMENT = preload("uid://bkah0tk8xfk52")

const COOKING_METHOD_EVAL_TEMPLATE = preload("uid://bf4xqq4l3xlpo")
const LAYER_ORDER_EVAL_TEMPLATE = preload("uid://b7ye02172v6ql")
const MAIN_INGREDIENT_EVAL_TEMPLATE = preload("uid://cbwruh5nh170o")


func _ready() -> void:
	self.hide()


# check if each burger layer matches the alien order
func evaluate_burger(burger : RecipeBook, alien_order : RecipeBook) -> void:
	
	#reversing the recipe arrays so it can evaluate from top-down
	burger.recipes.reverse()
	alien_order.recipes.reverse()
	
	#show "exploded view" of burger for evaluation
	display_burger(burger)
	self.show()
	
	for burger_layer : Recipe in burger.recipes:
		#skipping over the burger buns
		if burger_layer.type == Recipe.Type.MEAL_TYPE:
			continue
		
		await show_layer_evaluation(burger, burger_layer)
		
		#grabs the main ingredient and cooking order of the burger layer and checks if there is a match in the alien's order
		var main_ingredient : Ingredient = burger_layer.get_main_ingredient()
		var cooking_method : Ingredient = burger_layer.get_cooking_method()
		var alien_order_match : Recipe = alien_order.get_recipe_by_ingredient(main_ingredient)
		var correct_recipe_bonus : int = burger_layer.get_bonus_tip()
		var origin_global_pos : Vector2
		
		#grabs the HBoxContainer (row) for the current burger layer
		var burger_layer_row := burger_layers.get_child(burger.recipes.find(burger_layer))
		
		if alien_order_match != null: # This means there is a match on the main ingredient of the burger layer being evaluated

			await burger_layer_ingredient_display(burger_layer_row, main_ingredient, true)
			
			if burger_layer == alien_order_match: # to determine if cooking method is the same
				
				await burger_layer_cooking_method_display(burger_layer_row, cooking_method, true)

				print("The burger layer is cooked properly too!")
				
				# add tip and do some coin juice
				
				origin_global_pos = burger_layer_row.get_child(2).alien_word.global_position + burger_layer_row.get_child(2).alien_word.get_size()/2
				await tip_jar.add_bonus_tip(correct_recipe_bonus, origin_global_pos)
				
				#checks if the burger layer is in the correct position per the alien order
				if burger.recipes.find(burger_layer) == alien_order.recipes.find(alien_order_match) + 1:
					
					await burger_layer_order_display(burger_layer_row, true)
					
					# add tip and do some coin juice
					var correct_order_bonus : int = burger_layer.get_bonus_tip()
					origin_global_pos = burger_layer_row.get_child(3).alien_word.global_position + burger_layer_row.get_child(2).alien_word.get_size()/2
					await tip_jar.add_bonus_tip(correct_recipe_bonus, origin_global_pos)

				else:
					print("But the layer is not in the correct order.")
					
					await burger_layer_order_display(burger_layer_row, false)
			else:
				print("However, the burger layer is NOT cooked properly.")
				
				await burger_layer_cooking_method_display(burger_layer_row, cooking_method, false)
		else:
			print("The customer did not ask for ", burger_layer.name, " in their burger!")
			
			await burger_layer_ingredient_display(burger_layer_row, main_ingredient, false)
		
		await hide_layer_evaluation(burger, burger_layer)
	
	next_customer_button.show()


# handles the UI for the ingredient part of the burger layer evaluation
func burger_layer_ingredient_display(burger_layer_row : HBoxContainer, main_ingredient : Ingredient, is_match: bool) -> void:

	var alien_ingredient_info : TranslationInfo = main_ingredient.get_alien_ingredient_info(DayPlanner.current_alien.alien_race)
	
	var main_ingredient_success_texture : Texture
	if is_match:
		if alien_ingredient_info.percent_learned == 100:
			main_ingredient_success_texture = main_ingredient.translated_name
		else:
			main_ingredient_success_texture = alien_ingredient_info.alien_word
	else:
		main_ingredient_success_texture = TEMP_X
	
	# grabbing the main ingredient evaluation segment for the burger layer
	var main_ingredient_match_segment : EvaluationSegment = burger_layer_row.get_child(1)
	
	# morphing from template to actual main ingredient word
	var ingredient_tween = create_tween()
	ingredient_tween.tween_property(main_ingredient_match_segment.alien_word, "modulate:a", 0, 1.0)
	ingredient_tween.tween_callback(func(): main_ingredient_match_segment.alien_word.texture = main_ingredient_success_texture)
	ingredient_tween.tween_property(main_ingredient_match_segment.alien_word, "modulate:a", 1, 1.0)
	await ingredient_tween.finished
	

	#learn the main ingredient
	if is_match and alien_ingredient_info.percent_learned < 100:
		main_ingredient_match_segment.learn_progress_bar.value = alien_ingredient_info.percent_learned
		main_ingredient_match_segment.learn_progress_bar.show()
		var tween = create_tween()
		tween.tween_property(main_ingredient_match_segment.learn_progress_bar, "value", alien_ingredient_info.percent_learned + 25, 2.0 )
		await tween.finished
		
		if main_ingredient_match_segment.learn_progress_bar.value == 100:
			var word_learned_tween = create_tween()
			word_learned_tween.tween_property(main_ingredient_match_segment.alien_word, "modulate:a", 0, 1.0)
			word_learned_tween.tween_callback(func(): main_ingredient_match_segment.alien_word.texture = main_ingredient.translated_name)
			word_learned_tween.tween_property(main_ingredient_match_segment.alien_word, "modulate:a", 1, 1.0)
			await word_learned_tween.finished
		
		main_ingredient.learn_ingredient()


# handles the UI for the cooking method part of the burger layer evaluation
func burger_layer_cooking_method_display(burger_layer_row : HBoxContainer, cooking_method : Ingredient, is_match : bool) -> void:
	
	var new_cooking_method_texture : Texture
	var alien_cooking_info : TranslationInfo
	
	# grabbing the cooking method evaluation segment for the burger layer
	var cooking_method_match_segment : EvaluationSegment = burger_layer_row.get_child(2)
	
	if is_match:
		if cooking_method == null:
			new_cooking_method_texture = TEMP_RAW
		else:
			alien_cooking_info = cooking_method.get_alien_ingredient_info(DayPlanner.current_alien.alien_race)
			if alien_cooking_info.percent_learned == 100:
				new_cooking_method_texture = cooking_method.translated_name
			else:
				new_cooking_method_texture = alien_cooking_info.alien_word
	else:
		new_cooking_method_texture = TEMP_X
	
	var cooking_tween = create_tween()
	cooking_tween.tween_property(cooking_method_match_segment.alien_word, "modulate:a", 0, 1.0)
	cooking_tween.tween_callback(func(): cooking_method_match_segment.alien_word.texture = new_cooking_method_texture)
	cooking_tween.tween_property(cooking_method_match_segment.alien_word, "modulate:a", 1, 1.0)
	await cooking_tween.finished
	
	#learn the cooking method
	if is_match and cooking_method != null and alien_cooking_info.percent_learned < 100:
		cooking_method_match_segment.learn_progress_bar.value = alien_cooking_info.percent_learned
		cooking_method_match_segment.learn_progress_bar.show()
		var tween = create_tween()
		tween.tween_property(cooking_method_match_segment.learn_progress_bar, "value", alien_cooking_info.percent_learned + 25, 2.0 )
		await tween.finished
		
		if cooking_method_match_segment.learn_progress_bar.value == 100:
			var word_learned = create_tween()
			word_learned.tween_property(cooking_method_match_segment.alien_word, "modulate:a", 0, 1.0)
			word_learned.tween_callback(func(): cooking_method_match_segment.alien_word.texture = cooking_method.translated_name)
			word_learned.tween_property(cooking_method_match_segment.alien_word, "modulate:a", 1, 1.0)
			await word_learned.finished
		
		cooking_method.learn_ingredient()

# handles the UI for the burger layer order part of the evaluation
func burger_layer_order_display(burger_layer_row : HBoxContainer, is_match : bool) -> void:
	
	var layer_order_success_texture : Texture
	if is_match:
		layer_order_success_texture = TEMP_CHECK
	else:
		layer_order_success_texture = TEMP_X
	
	# grabbing the layer order evaluation segment for the burger layer
	var layer_order_match_segment : EvaluationSegment = burger_layer_row.get_child(3)
	
	var layer_order_tween = create_tween()
	layer_order_tween.tween_property(layer_order_match_segment.alien_word, "modulate:a", 0, 1.0)
	layer_order_tween.tween_callback(func(): layer_order_match_segment.alien_word.texture = layer_order_success_texture)
	layer_order_tween.tween_property(layer_order_match_segment.alien_word, "modulate:a", 1, 1.0)
	await layer_order_tween.finished


func display_burger(burger : RecipeBook) -> void:
	
	for burger_layer : Recipe in burger.recipes:
		# Adding the image of the burger layer itself
		var new_layer : HBoxContainer = HBoxContainer.new()
		burger_layers.add_child(new_layer)
		var new_burger_layer : TextureRect = TextureRect.new()
		new_layer.add_child(new_burger_layer)
		new_burger_layer.texture = burger_layer.burger_image
		new_burger_layer.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		
		if burger_layer.type == Recipe.Type.MEAL_TYPE:
			continue
		
		#adding the Evaluation Segment "templates" for main ingredient, cooking method, and layer order
		var main_ingredient_eval_segment : EvaluationSegment = EVALUATION_SEGMENT.instantiate()
		new_layer.add_child(main_ingredient_eval_segment)
		main_ingredient_eval_segment.alien_word.texture = MAIN_INGREDIENT_EVAL_TEMPLATE
		main_ingredient_eval_segment.alien_word.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		main_ingredient_eval_segment.modulate.a = 0
		
		var cooking_method_eval_segment : EvaluationSegment = EVALUATION_SEGMENT.instantiate()
		new_layer.add_child(cooking_method_eval_segment)
		cooking_method_eval_segment.alien_word.texture = COOKING_METHOD_EVAL_TEMPLATE
		cooking_method_eval_segment.alien_word.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		cooking_method_eval_segment.modulate.a = 0
		
		var layer_order_eval_segment : EvaluationSegment = EVALUATION_SEGMENT.instantiate()
		new_layer.add_child(layer_order_eval_segment)
		layer_order_eval_segment.alien_word.texture = LAYER_ORDER_EVAL_TEMPLATE
		layer_order_eval_segment.alien_word.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
		layer_order_eval_segment.modulate.a = 0


func clear_burger() -> void:
	#clear any old burger info
	for child in burger_layers.get_children():
		child.queue_free()
	self.hide()

# displays the evaluation segments for the current burger layer
func show_layer_evaluation(burger : RecipeBook, burger_layer : Recipe) -> void:
	var burger_layer_row = burger_layers.get_child(burger.recipes.find(burger_layer))
	
	for child in burger_layer_row.get_children():
		var tween = create_tween()
		tween.tween_property(child, "modulate:a", 1, 1.0)
	
	await get_tree().create_timer(1.0).timeout

# hides the evaluation segments for the current burger layer (used for cleanup after evaluation)
func hide_layer_evaluation(burger : RecipeBook, burger_layer : Recipe) -> void:
	var burger_layer_row = burger_layers.get_child(burger.recipes.find(burger_layer))
	print ("burger layer row is: ", burger_layer_row)
	
	var evaluation_children := burger_layer_row.get_children()
	
	for i in range(1, evaluation_children.size()):
		var tween = create_tween()
		tween.tween_property(evaluation_children[i], "modulate:a", 0, 1.0)
	
	await get_tree().create_timer(1.0).timeout

func _on_next_customer_button_pressed() -> void:
	clear_burger()
	prepared_burger.new_burger() # to remove the burger, but do this better/cleaner
	alien.speech_bubble.hide()
	await alien.move_alien(alien_end.global_position)
	DayPlanner.next_customer()
	next_customer_button.hide()
