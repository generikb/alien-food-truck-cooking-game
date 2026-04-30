class_name ItemTransferData
extends Object


var station : Control
var recipe : Recipe
var preview : Control

func _init(item_station : Control, item_recipe : Recipe) -> void:
	self.station = item_station
	self.recipe = item_recipe
	#self.preview = item_preview

	#self.preview.tree_exiting.connect(_on_tree_exiting)


func _on_tree_exiting() -> void:
	print("the preview is exiting the tree")
