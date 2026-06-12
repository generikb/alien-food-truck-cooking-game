class_name EvaluationSegment
extends Control

@onready var alien_word: TextureRect = %AlienWord
@onready var learn_progress_bar: TextureProgressBar = %LearnProgressBar



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	learn_progress_bar.hide()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
