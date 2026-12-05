extends Node

var pause_overlay: Control


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_parent().toggle_pause()
		get_viewport().set_input_as_handled()
