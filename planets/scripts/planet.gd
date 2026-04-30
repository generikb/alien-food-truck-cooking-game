class_name Planet
extends Resource

@export var name : String
@export var alien_inhabitants : Dictionary[AlienResource, int]


func get_total_weight() -> int:
	var total : int = 0
	for weight in alien_inhabitants.values():
		total += weight
	print("the total weight is: ", total)
	return total

func pick_random_alien() -> AlienResource:
	var random_weight = randf() * get_total_weight()
	print("random weight is: ", random_weight)
	var current_sum = 0
	for alien_resource : AlienResource in alien_inhabitants.keys():
		var weight = alien_inhabitants[alien_resource]
		#print("we're looking at the weight of: ", alien_name, " with a weight of: ", weight)
		current_sum += weight
		if random_weight <= current_sum:
			#print("the random alien is: ", alien_name)
			return alien_resource
	return null
