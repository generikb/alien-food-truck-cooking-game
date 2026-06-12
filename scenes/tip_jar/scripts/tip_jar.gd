class_name TipJar
extends Control


@onready var jar_mouth: Marker2D = $JarMouth

const COIN = preload("uid://ccd2fr03mkwst")


	
func add_bonus_tip(bonus_tip_amount : int, starting_pos : Vector2) -> void:
	print("the bonus tip amount for the whole recipe is: ", bonus_tip_amount)
	for i in range(bonus_tip_amount):
		var coin : Coin = COIN.instantiate()
		get_tree().root.add_child(coin)
		
		var offset_range : float = 40
		var random_offset : Vector2 = Vector2(randf_range(-offset_range, offset_range), randf_range(-offset_range, offset_range))
		coin.global_position = starting_pos + random_offset
		
		var coin_tween = create_tween()
		coin_tween.tween_property(coin, "global_position", jar_mouth.global_position + random_offset, 0.5)
		coin_tween.tween_property(coin, "modulate:a", 0, 1.0)
		coin_tween.tween_callback(coin.queue_free)
		
		await get_tree().create_timer(0.25).timeout
		
		
		Global.update_money(1)
		print("adding coin to jar! New total is: ", Global.money)
