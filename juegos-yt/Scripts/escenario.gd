extends Node2D

const CITY_ART := {
	"city1": "res://Assets/Escenario/PNG/City1/Bright/City1.png",
	"city2": "res://Assets/Escenario/PNG/City2/Bright/City2.png",
	"city3": "res://Assets/Escenario/PNG/City3/Bright/City3.png",
	"city4": "res://Assets/Escenario/PNG/City4/Bright/City4.png"
}

@onready var sfx_victory: AudioStreamPlayer = $SfxVictory

var _pause_button: Button
var _pause_overlay: CenterContainer
var _pause_dim: ColorRect
var _pause_panel: PanelContainer
var _settings_panel: PanelContainer
var _victory_panel: PanelContainer
var _victory_shown := false


func _ready() -> void:
	sfx_victory.process_mode = Node.PROCESS_MODE_ALWAYS
	_apply_selected_city()
	_build_pause_menu()


func _apply_selected_city() -> void:
	var city_id: String = GameManager.selected_city
	var path: String = CITY_ART.get(city_id, CITY_ART["city1"])
	var background := Sprite2D.new()
	background.name = "SelectedCityBackground"
	background.texture = load(path) as Texture2D
	background.position = Vector2(576, 324)
	background.scale = Vector2(0.6, 0.6)
	background.z_index = -100
	add_child(background)
	move_child(background, 0)
	$Fondo.hide()
	var camera := get_node_or_null("Camera2D") as Camera2D
	if camera:
		camera.limit_left = 0
		camera.limit_top = 0
		camera.limit_right = 1152
		camera.limit_bottom = 648
		camera.limit_smoothed = true
		camera.enabled = true


func _build_pause_menu() -> void:
	var controller := Node.new()
	controller.name = "PauseController"
	controller.process_mode = Node.PROCESS_MODE_ALWAYS
	controller.set_script(load("res://Scripts/pause_controller.gd"))
	add_child(controller)

	var layer := CanvasLayer.new()
	layer.name = "PauseCanvas"
	layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(layer)

	_pause_button = Button.new()
	_pause_button.name = "PauseButton"
	_pause_button.text = "|| Pausa"
	_pause_button.custom_minimum_size = Vector2(100, 40)
	_pause_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_pause_button.position = Vector2(-112, 12)
	layer.add_child(_pause_button)
	_pause_button.pressed.connect(toggle_pause)

	_pause_dim = ColorRect.new()
	_pause_dim.name = "PauseDim"
	_pause_dim.color = Color(0.0, 0.0, 0.0, 0.68)
	_pause_dim.mouse_filter = Control.MOUSE_FILTER_STOP
	_pause_dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pause_dim.visible = false
	layer.add_child(_pause_dim)

	_pause_overlay = CenterContainer.new()
	_pause_overlay.name = "PauseMenu"
	_pause_overlay.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	_pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_pause_overlay.visible = false
	layer.add_child(_pause_overlay)

	_pause_panel = _new_panel("PausePanel")
	_pause_overlay.add_child(_pause_panel)
	var pause_buttons := _new_button_list(_pause_panel)
	_add_menu_button(pause_buttons, "Pausa", Callable())
	_add_menu_button(pause_buttons, "Regresar", _resume_game)
	_add_menu_button(pause_buttons, "Ajustes", _open_settings)
	_add_menu_button(pause_buttons, "Salir", _exit_to_menu)

	_settings_panel = _new_panel("PauseSettings")
	_settings_panel.visible = false
	_pause_overlay.add_child(_settings_panel)
	var settings := _new_button_list(_settings_panel)
	var settings_title := Label.new()
	settings_title.text = "Ajustes"
	settings_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	settings.add_child(settings_title)
	var volume_label := Label.new()
	volume_label.text = "Volumen Master"
	settings.add_child(volume_label)
	var volume := HSlider.new()
	volume.min_value = 0.0
	volume.max_value = 1.0
	volume.step = 0.05
	var master_bus := AudioServer.get_bus_index("Master")
	volume.value = AudioServer.get_bus_volume_linear(master_bus) if master_bus >= 0 else 1.0
	volume.custom_minimum_size = Vector2(260, 28)
	volume.value_changed.connect(_set_master_volume)
	settings.add_child(volume)
	var fullscreen := CheckButton.new()
	fullscreen.text = "Pantalla completa"
	fullscreen.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	fullscreen.toggled.connect(_set_fullscreen)
	settings.add_child(fullscreen)
	_add_menu_button(settings, "Volver a Pausa", _close_settings)

	_victory_panel = _new_panel("VictoryPanel")
	_victory_panel.process_mode = Node.PROCESS_MODE_WHEN_PAUSED
	_victory_panel.visible = false
	_pause_overlay.add_child(_victory_panel)
	var victory_buttons := _new_button_list(_victory_panel)
	var victory_title := Label.new()
	victory_title.text = "¡VICTORIA! Enemigo derrotado"
	victory_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	victory_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	victory_buttons.add_child(victory_title)
	_add_menu_button(victory_buttons, "Volver a jugar", _replay_level)
	_add_menu_button(victory_buttons, "Elegir otro mapa / personaje", _choose_again)
	_add_menu_button(victory_buttons, "Menú Principal", _exit_to_menu)
	controller.set("pause_overlay", _pause_overlay)


func _new_panel(panel_name: String) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = panel_name
	panel.custom_minimum_size = Vector2(320, 0)
	return panel


func _new_button_list(panel: PanelContainer) -> VBoxContainer:
	var list := VBoxContainer.new()
	list.add_theme_constant_override("separation", 12)
	panel.add_child(list)
	return list


func _add_menu_button(parent: VBoxContainer, caption: String, callback: Callable) -> void:
	if not callback.is_valid():
		var title := Label.new()
		title.text = caption
		title.add_theme_font_size_override("font_size", 28)
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		parent.add_child(title)
		return
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(280, 44)
	parent.add_child(button)
	button.pressed.connect(callback)


func toggle_pause() -> void:
	if _victory_shown:
		return
	get_tree().paused = not get_tree().paused
	if get_tree().paused:
		_pause_button.hide()
		_pause_dim.show()
		_pause_overlay.show()
		_pause_panel.show()
		_settings_panel.hide()
	else:
		_pause_overlay.hide()
		_pause_dim.hide()
		_pause_button.show()


func _resume_game() -> void:
	get_tree().paused = false
	_pause_overlay.hide()
	_pause_dim.hide()
	_pause_button.show()


func _open_settings() -> void:
	_pause_panel.hide()
	_settings_panel.show()


func _close_settings() -> void:
	_settings_panel.hide()
	_pause_panel.show()


func _set_master_volume(value: float) -> void:
	var master_bus := AudioServer.get_bus_index("Master")
	if master_bus >= 0:
		AudioServer.set_bus_mute(master_bus, value <= 0.0)
		if value > 0.0:
			AudioServer.set_bus_volume_db(master_bus, linear_to_db(value))


func _set_fullscreen(enabled: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED)


func show_victory() -> void:
	if _victory_shown:
		return
	_victory_shown = true
	get_tree().paused = true
	_pause_button.hide()
	_pause_dim.show()
	_pause_overlay.show()
	_pause_panel.hide()
	_settings_panel.hide()
	_victory_panel.show()
	if sfx_victory.stream != null:
		sfx_victory.play()


func _replay_level() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _choose_again() -> void:
	get_tree().paused = false
	GameManager.change_scene_unpaused("res://Scenes/CharacterSelect.tscn")


func _exit_to_menu() -> void:
	get_tree().paused = false
	GameManager.change_scene_unpaused("res://Scenes/MainMenu.tscn")
