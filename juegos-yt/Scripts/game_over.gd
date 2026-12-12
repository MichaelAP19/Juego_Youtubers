extends CanvasLayer

const SOUND_ON := preload("res://Assets/Interfaz/buttoms/png/Buttons-Square/SoundOn/Default.png")
const SOUND_OFF := preload("res://Assets/Interfaz/buttoms/png/Buttons-Square/SoundOff/Default.png")


func _ready() -> void:
	$Panel/Content/RetryButton.pressed.connect(func(): get_tree().reload_current_scene())
	$Panel/Content/SoundButton.pressed.connect(_toggle_mute)


func _toggle_mute() -> void:
	var master_bus := AudioServer.get_bus_index("Master")
	if master_bus >= 0:
		var muted := not AudioServer.is_bus_mute(master_bus)
		AudioServer.set_bus_mute(master_bus, muted)
		$Panel/Content/SoundButton.texture_normal = SOUND_OFF if muted else SOUND_ON
