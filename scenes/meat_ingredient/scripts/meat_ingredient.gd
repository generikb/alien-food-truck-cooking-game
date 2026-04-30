class_name MeatIngredient
extends Control

@export var recipe: Recipe
@onready var meat_image: TextureRect = $MeatImage

var is_dragging : bool = false

func _ready() -> void:
	#meat_image.texture = recipe.pantry_image
	pass

func _get_drag_data(at_position: Vector2) -> Variant:

	var preview = meat_image.duplicate()
	var preview_control = Control.new()
	preview_control.add_child(preview)
	preview.position = Vector2.ZERO - at_position
	
	var drag_data = ItemTransferData.new(self, recipe)
	
	set_drag_preview(preview_control)
	is_dragging = true
	print("testing something when you drag meat")
	Events.dragging_meat.emit()
	return drag_data


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_DRAG_END:
			if (not self.is_drag_successful() and is_dragging):
				is_dragging = false
			elif is_dragging:
				is_dragging = false
