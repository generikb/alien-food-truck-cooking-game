class_name TrashCanTemp
extends PanelContainer




func _can_drop_data(_at_position: Vector2, _data: Variant) -> bool:
	return true

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if data is ItemTransferData:
		if data.station is CookingStation:
			data.station.remove_food()
		elif data.station is BurgerLayer:
			data.station.get_parent().remove_layer()
			Events.burger_layer_removed.emit()
