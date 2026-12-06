extends Control

@onready var main_buttons: VBoxContainer = $MainButtons
@onready var settings_panel: PanelContainer = $SettingsPanel
@onready var volume_slider: HSlider = $SettingsPanel/Content/VolumeSlider
@onready var fullscreen_toggle: CheckButton = $SettingsPanel/Content/FullscreenToggle


func _ready() -> void:
	$MainButtons/PlayButton.pressed.connect(_start_game)
	$MainButtons/SettingsButton.pressed.connect(_open_settings)
	$MainButtons/QuitButton.pressed.connect(_quit_game)
	$SettingsPanel/Content/BackButton.pressed.connect(_close_settings)
	volume_slider.value = AudioServer.get_bus_volume_linear(0)
	volume_slider.value_changed.connect(_set_volume)
	fullscreen_toggle.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	fullscreen_toggle.toggled.connect(_set_fullscreen)


func _start_game() -> void:
	GameManager.change_scene_unpaused("res://Scenes/CharacterSelect.tscn")


func _open_settings() -> void:
	main_buttons.hide()
	settings_panel.show()


func _close_settings() -> void:
	settings_panel.hide()
	main_buttons.show()


func _quit_game() -> void:
	get_tree().paused = false
	get_tree().quit()


func _set_volume(value: float) -> void:
	AudioServer.set_bus_mute(0, value <= 0.0)
	if value > 0.0:
		AudioServer.set_bus_volume_db(0, linear_to_db(value))


func _set_fullscreen(enabled: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED)
