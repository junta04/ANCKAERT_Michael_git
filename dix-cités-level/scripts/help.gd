extends Control

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("quit"):
		var help = %Help
		help.hide()
		get_viewport().set_input_as_handled()
