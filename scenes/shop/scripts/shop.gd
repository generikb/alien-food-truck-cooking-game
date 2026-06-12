extends Control

@onready var panel: Panel = $Panel




func _ready() -> void:
	self.position.y = -panel.size.y


func end_day() -> void:
	var tween = create_tween()
	tween.tween_property(self, "position:y", 0, 2.0)


func start_day() -> void:
	var tween = create_tween()
	tween.tween_property(self, "position:y", -panel.size.y, 2.0)
	await tween.finished


func _on_button_pressed() -> void:
	await start_day()
	DayPlanner.customer_count = 0
	DayPlanner.next_customer()
