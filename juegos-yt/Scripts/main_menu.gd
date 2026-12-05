extends Control

var main_buttons: VBoxContainer
var settings_panel: PanelContainer
var volume_slider: HSlider
var fullscreen_toggle: CheckButton


func _ready() -> void:
	_build_ui()


func _build_ui() -> void:
	var background := ColorRect.new()
	background.color = Color("171d2b")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	main_buttons = VBoxContainer.new()
	main_buttons.add_theme_constant_override("separation", 14)
	center.add_child(main_buttons)
	var title := Label.new()
	title.text = "MONSTER CITY"
	title.add_theme_font_size_override("font_size", 36)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main_buttons.add_child(title)
	_add_button(main_buttons, "Jugar", _start_game)
	_add_button(main_buttons, "Ajustes", _open_settings)
	_add_button(main_buttons, "Salir", _quit_game)
	settings_panel = PanelContainer.new()
	settings_panel.visible = false
	settings_panel.set_anchors_preset(Control.PRESET_CENTER)
	settings_panel.position = Vector2(-190, -150)
	settings_panel.custom_minimum_size = Vector2(380, 300)
	add_child(settings_panel)
	var settings := VBoxContainer.new()
	settings.add_theme_constant_override("separation", 14)
	settings_panel.add_child(settings)
	var settings_title := Label.new()
	settings_title.text = "Ajustes"
	settings_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	settings.add_child(settings_title)
	var volume_label := Label.new()
	volume_label.text = "Volumen"
	settings.add_child(volume_label)
	volume_slider = HSlider.new()
	volume_slider.min_value = 0.0
	volume_slider.max_value = 1.0
	volume_slider.step = 0.05
	volume_slider.value = AudioServer.get_bus_volume_linear(0)
	settings.add_child(volume_slider)
	volume_slider.value_changed.connect(_set_volume)
	fullscreen_toggle = CheckButton.new()
	fullscreen_toggle.text = "Pantalla completa"
	fullscreen_toggle.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	settings.add_child(fullscreen_toggle)
	fullscreen_toggle.toggled.connect(_set_fullscreen)
	_add_button(settings, "Volver", _close_settings)


func _add_button(parent: Container, caption: String, callback: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(240, 48)
	parent.add_child(button)
	button.pressed.connect(callback)
	return button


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
