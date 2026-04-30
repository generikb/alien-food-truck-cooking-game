extends Node

enum ALIEN_RACE {QBERT, ACKACK, BOWZER, NYOOMA}

var money : int = 0

signal money_changed(amount : int)


func update_money(amount : int) -> void:
	money = clampi(money + amount, 0, 9999)
	money_changed.emit(money)
