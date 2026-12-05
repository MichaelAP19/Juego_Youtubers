extends Control

@onready var main_buttons: CenterContainer = $MainButtons
@onready var settings_panel: PanelContainer = $SettingsPanel
@onready var volume_slider: HSlider = $SettingsPanel/SettingsContent/VolumeSlider


func _ready() -> void:
	settings_panel.hide()
	volume_slider.value = AudioServer.get_bus_volume_linear(0)


func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/escenario.tscn")


func _on_settings_pressed() -> void:
	main_buttons.hide()
	settings_panel.show()


func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_back_pressed() -> void:
	settings_panel.hide()
	main_buttons.show()


func _on_volume_changed(value: float) -> void:
	AudioServer.set_bus_mute(0, value <= 0.0)
	if value > 0.0:
		AudioServer.set_bus_volume_db(0, linear_to_db(value))
