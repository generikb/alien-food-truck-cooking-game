class_name DebugVocabularyInfo
extends Control

@export var ingredient : Ingredient
@onready var ingredient_label: Label = %IngredientLabel
@onready var progress_bar: ProgressBar = $HBoxContainer/ProgressBar



func _ready() -> void:
	Events.update_vocabulary_percentage.connect(update_progress)
	#ingredient_label.text = ingredient.translated_name
	#update_progress()
	


func update_progress() -> void:
	progress_bar.value = ingredient.get_alien_ingredient_info(DayPlanner.current_alien.alien_race).percent_learned
