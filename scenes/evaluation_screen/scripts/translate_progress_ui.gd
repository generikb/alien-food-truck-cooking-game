class_name TranslationProgressUI
extends VBoxContainer


@onready var alien_word: TextureRect = %AlienWord
@onready var red_x: TextureRect = %RedX
@onready var green_check: TextureRect = %GreenCheck
@onready var ui_wrapper: Control = $UIWrapper


@onready var progress_bar: ProgressBar = %ProgressBar


func _ready() -> void:
	red_x.hide()
	green_check.hide()

func flag_check_or_x(is_match : bool) -> void:
	if is_match:
		green_check.show()
	else:
		red_x.show()
