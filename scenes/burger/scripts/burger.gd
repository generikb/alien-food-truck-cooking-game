class_name Burger
extends VBoxContainer

const BURGER_LAYER = preload("uid://cn3c8llxqsn8t")

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	render_layers()


func render_layers() -> void:
	var layer_count : int = get_child_count() - 1
	for layer in get_children():
		if layer is BurgerLayer:
			layer.z_index = layer_count
			layer_count -= 1

func add_layer(layer : Recipe) -> void:
	var new_layer = BurgerLayer.new(layer)
	add_child(new_layer)
	move_child(new_layer, 0)

func remove_layer() -> void:
	print("previous child count is: ", get_child_count())
	if get_child_count() > 0:
		get_child(0).queue_free()
	print("new child count is: ", get_child_count())

func new_burger() -> void:
	for layer : BurgerLayer in get_children():
		layer.queue_free()

func _on_child_order_changed() -> void:
	render_layers()

func _can_drop_data(_at_position: Vector2, _data: Variant) -> bool:
	return true

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if data is ItemTransferData:
		add_layer(data.recipe)
		Events.burger_layer_added.emit(data.recipe)
		
		if data.station is CookingStation:
			data.station.remove_food()
