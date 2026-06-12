extends Node2D

@onready var pantry_component: PantryComponent = $PantryComponent
@onready var cooking_component: CookingComponent = $CookingComponent
@onready var evaluation_screen: EvaluationScreen = %EvaluationScreen

@onready var alien: Alien = %Alien
@onready var burger: Burger = %Burger


@onready var alien_start: Marker2D = %AlienStart
@onready var alien_order: Marker2D = %AlienOrder
@onready var alien_end: Marker2D = %AlienEnd
@onready var new_burger_button: Button = %NewBurgerButton
@onready var serve_burger_button: Button = %ServeBurgerButton

const BURGER = preload("uid://csx5viqc4y0wo")
const BURGER_TOP = preload("uid://dlu0073v7ljru")


func _ready() -> void:
	DayPlanner.start_day()
	new_customer()
	Events.new_customer.connect(new_customer)
	
	
func new_customer() -> void:
	burger.new_burger()
	#alien.alien_image.position = alien_start.position - Vector2(alien.alien_image.size.x/2, alien.alien_image.size.y)
	alien.alien_image.global_position = alien_start.global_position
	alien.setup_alien()
	#await alien.move_alien(alien_order.position - Vector2(alien.alien_image.size.x/2, alien.alien_image.size.y))
	await alien.move_alien(alien_order.global_position)
	alien.generate_order()
	cooking_component.create_new_meal()


func _on_new_burger_button_pressed() -> void:
	cooking_component.add_to_meal(BURGER)
	burger.add_layer(BURGER)


func _on_serve_burger_button_pressed() -> void:
	cooking_component.add_to_meal(BURGER_TOP)
	burger.add_layer(BURGER_TOP)
	#evaluation_screen.evaluate_order(alien.food_order, cooking_component.meal)
	evaluation_screen.evaluate_burger(cooking_component.meal, alien.food_order)

	Events.update_vocabulary_percentage.emit()
