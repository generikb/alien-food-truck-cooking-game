class_name MeatRack
extends Control

@export var pantry_component : PantryComponent

@onready var meat_rack_h_box: HBoxContainer = %MeatRackHBox
@onready var margin_container: MarginContainer = $PanelContainer/MarginContainer

const MEAT_INGREDIENT = preload("uid://djqq2acg8b32b")

var meat_rack_length : float
var is_meat_rack_open : bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	load_rack()
	get_meat_rack_length()
	Events.dragging_meat.connect(close_meat_rack)



func load_rack() -> void:
	for ingredient in pantry_component.master_recipe_book.recipes:
		if (ingredient.type == Recipe.Type.MEATS and ingredient.ingredients.size() == 1):
			add_meat(ingredient)



func add_meat(meat : Recipe) -> void:
	var new_meat : MeatIngredient = MEAT_INGREDIENT.instantiate()
	
	# move this over to the meat_ingredient scene to set it up cleaner
	var new_meat_hook : Control = Control.new()
	meat_rack_h_box.add_child(new_meat_hook)
	new_meat_hook.add_child(new_meat)
	new_meat_hook.custom_minimum_size.x = 100
	new_meat.meat_image.texture = meat.burger_image
	new_meat.recipe = meat
	new_meat.rotation_degrees = 90.0
	

func get_meat_rack_length() -> void:
	var meat_count : int = meat_rack_h_box.get_child_count()
	print("there are ", meat_count, " meats on the rack")
	meat_rack_length = (meat_count * 100) + margin_container.get_theme_constant("margin_left") - 100



func open_meat_rack() -> void:
	if not is_meat_rack_open:
		var tween = create_tween()
		tween.tween_property(self, "position:x", -meat_rack_length, 2.0).as_relative().set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		is_meat_rack_open = true

func close_meat_rack() -> void:
	if is_meat_rack_open:
		var tween = create_tween()
		tween.tween_property(self, "position:x", meat_rack_length, 1.0).as_relative().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
		is_meat_rack_open = false

func _on_meat_button_pressed() -> void:
	if not is_meat_rack_open:
		open_meat_rack()
	else:
		close_meat_rack()
