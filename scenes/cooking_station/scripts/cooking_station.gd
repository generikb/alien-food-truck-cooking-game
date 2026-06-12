class_name CookingStation
extends Control


@export var cooking_component : CookingComponent
@export var cooking_method : CookingMethod
@onready var cooking_timer: CookingTimer = %CookingTimer
@onready var station_image: TextureRect = $StationImage


var recipe : Recipe
var cooked_food : TextureRect
var is_dragging : bool = false

func _ready() -> void:
	station_image.texture = cooking_method.cooking_station_image


# add food to cooking station and initiate cooking timer
func add_food(raw_food_recipe : Recipe) -> void:
	recipe = raw_food_recipe
	cooked_food = TextureRect.new()
	cooked_food.texture = raw_food_recipe.burger_image
	cooked_food.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	add_child(cooked_food)
	await cooking_timer.start_cook(5)
	recipe = cooking_component.cook_food(raw_food_recipe, cooking_method)
	cooked_food.texture = recipe.burger_image
	


func remove_food() -> void:
	remove_child(cooked_food)


func _can_drop_data(_at_position: Vector2, _data: Variant) -> bool:
	return true

func _get_drag_data(at_position: Vector2) -> Variant:
	var preview = cooked_food.duplicate()
	var preview_control = Control.new()
	preview_control.add_child(preview)
	preview.position = Vector2.ZERO - at_position/2
	
	var drag_data = ItemTransferData.new(self, recipe)
	set_drag_preview(preview_control)
	
	cooked_food.hide()
	cooking_timer.reset_timer()
	is_dragging = true
	
	return drag_data

func _drop_data(at_position: Vector2, data: Variant) -> void:
	if data is ItemTransferData:
		add_food(data.recipe)
		
		if data.station is BurgerLayer:
			data.station.get_parent().remove_layer()
			Events.burger_layer_removed.emit()
			

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_DRAG_END:
			if (not self.is_drag_successful() and is_dragging):
				cooked_food.show()
				is_dragging = false
			elif is_dragging:
				is_dragging = false
