class_name Friend

extends PNJ

var ally

func _init() -> void:
	source = GameManager.selected_character.get_ally()
	pos=200.0 + ((GameManager.i-1) * 100.0)
	name = "NoPlayer" + str(GameManager.i+1)
	target=GameManager.player
