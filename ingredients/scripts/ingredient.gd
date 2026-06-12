class_name Ingredient
extends Resource

enum Type {MEAL_TYPE, MEATS, VEGGIES, TOPPINGS, SAUCES, COOKING_METHOD}

@export var name : String
@export var cost : int = 0
@export var bonus_tip : int = 0
@export var type : Type
@export var translated_name : AtlasTexture

@export var vocabulary : Array[TranslationInfo] = []

func learn_ingredient() -> void:
	var alien_ingredient_info : TranslationInfo = get_alien_ingredient_info(DayPlanner.current_alien.alien_race)
	alien_ingredient_info.percent_learned = clampi(alien_ingredient_info.percent_learned + 25, 0, 100)
	print(translated_name, " is now ", alien_ingredient_info.percent_learned, "% learned!")

func has_learned_ingredient_name() -> bool:
	var alien_ingredient_info : TranslationInfo = get_alien_ingredient_info(DayPlanner.current_alien.alien_race)
	return alien_ingredient_info.percent_learned == 100

func get_alien_ingredient_info(alien_race) -> TranslationInfo:
	for info : TranslationInfo in vocabulary:
		if info.alien_race == alien_race:
			#print(name, " - ", info.alien_word, ": ", info.percent_learned)
			return info
	return null
