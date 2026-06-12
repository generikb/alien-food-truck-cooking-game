class_name CookingTimer
extends Control


@onready var timer_progress_bar: TextureProgressBar = $TimerProgressBar

var timer_tween : Tween

func _ready() -> void:
	self.hide()

func start_cook(duration: int) -> void:
	self.show()
	timer_tween = create_tween()
	timer_tween.tween_property(timer_progress_bar, "value", 100, duration)
	await timer_tween.finished
	#reset_timer()


func reset_timer() -> void:
	timer_tween.kill()
	var reset_tween = create_tween()
	reset_tween.tween_property(self, "modulate:a", 0, 1.0)
	await reset_tween.finished
	self.hide()
	self.modulate.a = 1
	timer_progress_bar.value = 0
