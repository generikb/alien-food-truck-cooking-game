class_name DebugFoodMaker
extends Node

const GRILLED_CARROT = preload("uid://cg8prreinlhce")
const GRILLED_FISH = preload("uid://eeu4n0p06qng")
const RAW_CARROT = preload("uid://dhpk4nhd1fip0")
const RAW_FISH = preload("uid://dxnofgvp8fooi")
const BURGER = preload("uid://csx5viqc4y0wo")
const BURGER_TOP = preload("uid://dlu0073v7ljru")



@export var pantry_component : PantryComponent
@export var cooking_component : CookingComponent
@export var burger : Burger
@export var alien : Alien

@onready var alien_order: Label = %AlienOrder
@onready var meal_prep: Label = %MealPrep
@onready var serve_meal_button: Button = %ServeMealButton

@onready var money_label: Label = $MoneyPanel/HBoxContainer/MoneyLabel


signal next_customer

func _ready() -> void:
	Global.money_changed.connect(update_money)

# Called when the node enters the scene tree for the first time.
func setup_food_maker() -> void:
	alien.food_order_requested.connect(display_food_order)
	cooking_component.meal_updated.connect(display_meal)


func display_food_order() -> void:
	alien_order.text = alien.food_order_label_text

func display_meal(meal : RecipeBook) -> void:
	#var meal_prep_text : String = ""
	#for food : Recipe in meal.recipes:
		#meal_prep_text += food.translated_name + " "
	#
	#meal_prep.text = meal_prep_text
	pass


func _on_add_burger_pressed() -> void:
	cooking_component.add_to_meal(BURGER)
	burger.add_layer(BURGER)


func _on_add_raw_fish_pressed() -> void:
	cooking_component.add_to_meal(RAW_FISH)
	burger.add_layer(RAW_FISH)


func _on_add_grilled_fish_pressed() -> void:
	cooking_component.add_to_meal(GRILLED_FISH)
	burger.add_layer(GRILLED_FISH)


func _on_add_raw_carrot_pressed() -> void:
	cooking_component.add_to_meal(RAW_CARROT)
	burger.add_layer(RAW_CARROT)


func _on_add_grilled_carrot_pressed() -> void:
	cooking_component.add_to_meal(GRILLED_CARROT)
	burger.add_layer(GRILLED_CARROT)


func _on_serve_meal_button_pressed() -> void:
	burger.add_layer(BURGER_TOP)
	alien.evaluate_order(cooking_component.meal)
	Events.update_vocabulary_percentage.emit()


func _on_next_order_button_pressed() -> void:
	next_customer.emit()
	meal_prep.text = ""
	burger.new_burger()

func update_money(amount : int) -> void:
	money_label.text = str(amount)
	
