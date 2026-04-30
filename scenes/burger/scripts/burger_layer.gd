class_name BurgerLayer
extends TextureRect


var recipe : Recipe
var is_dragging : bool = false

func _init(item_recipe : Recipe) -> void:
	texture = item_recipe.burger_image
	recipe = item_recipe
	

func _get_drag_data(at_position: Vector2) -> Variant:
	if get_index() > 0:
		return
		
	var preview = TextureRect.new()
	preview.texture = texture
	var preview_control = Control.new()
	preview_control.add_child(preview)
	preview.position = Vector2.ZERO - at_position
	
	var drag_data = ItemTransferData.new(self, recipe)
	set_drag_preview(preview_control)
	
	self.hide()
	is_dragging = true
	
	return drag_data

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_DRAG_END:
			if (not self.is_drag_successful() and is_dragging):
				self.show()
				is_dragging = false
			elif is_dragging:
				is_dragging = false
