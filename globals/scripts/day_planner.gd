extends Node

@export var planets : Array[Planet]
@export var customers_per_day : int = 3
@export var current_planet : Planet

var customer_count : int = 0
var current_alien : AlienResource


func start_day() -> void:
	next_customer()


func next_customer() -> void:
	customer_count += 1
	if customer_count > customers_per_day:
		print("That's all the customers today!")
		Shop.end_day()
		return
	
	current_alien = current_planet.pick_random_alien()
	print("new alien is: ", current_alien.alien_race)
	Events.new_customer.emit()
