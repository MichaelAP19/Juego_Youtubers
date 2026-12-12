extends CanvasLayer

@onready var _pause_button: TextureButton = $PauseButton
@onready var _dim: ColorRect = $Dim
@onready var _menu: Control = $PauseMenu
@onready var _pause_panel: PanelContainer = $PauseMenu/PausePanel
@onready var _settings_panel: PanelContainer = $PauseMenu/SettingsPanel
@onready var _victory_panel: PanelContainer = $PauseMenu/VictoryPanel
@onready var _volume: HSlider = $PauseMenu/SettingsPanel/Content/VolumeSlider
@onready var _fullscreen: CheckButton = $PauseMenu/SettingsPanel/Content/FullscreenToggle
@onready var _sound_button: TextureButton = $PauseMenu/PausePanel/Interior/Content/QuickActions/SoundButton
@onready var _victory_audio: AudioStreamPlayer = get_parent().get_node_or_null("SfxVictory") as AudioStreamPlayer

const SOUND_ON := preload("res://Assets/Interfaz/buttoms/png/Buttons-Square/SoundOn/Default.png")
const SOUND_OFF := preload("res://Assets/Interfaz/buttoms/png/Buttons-Square/SoundOff/Default.png")

var _victory_shown := false


func _ready() -> void:
	_pause_button.pressed.connect(toggle_pause)
	$PauseMenu/PausePanel/Interior/Content/ResumeButton.pressed.connect(_resume_game)
	$PauseMenu/PausePanel/Interior/Content/QuickActions/RestartButton.pressed.connect(_replay_level)
	$PauseMenu/PausePanel/Interior/Content/QuickActions/SoundButton.pressed.connect(_toggle_mute)
	$PauseMenu/PausePanel/Interior/Content/SettingsButton.pressed.connect(_open_settings)
	$PauseMenu/PausePanel/Interior/Content/ExitButton.pressed.connect(_exit_to_menu)
	$PauseMenu/SettingsPanel/Content/BackButton.pressed.connect(_close_settings)
	$PauseMenu/VictoryPanel/Content/ReplayButton.pressed.connect(_replay_level)
	$PauseMenu/VictoryPanel/Content/ChooseButton.pressed.connect(_choose_again)
	$PauseMenu/VictoryPanel/Content/MenuButton.pressed.connect(_exit_to_menu)
	var master_bus := AudioServer.get_bus_index("Master")
	_volume.value = AudioServer.get_bus_volume_linear(master_bus) if master_bus >= 0 else 1.0
	_volume.value_changed.connect(_set_master_volume)
	_fullscreen.button_pressed = DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
	_fullscreen.toggled.connect(_set_fullscreen)
	if is_instance_valid(_victory_audio):
		_victory_audio.process_mode = Node.PROCESS_MODE_ALWAYS


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not _victory_shown:
		toggle_pause()
		get_viewport().set_input_as_handled()


func toggle_pause() -> void:
	if _victory_shown:
		return
	if get_tree().paused:
		_resume_game()
	else:
		get_tree().paused = true
		_pause_button.hide()
		_dim.show()
		_menu.show()
		_pause_panel.show()
		_settings_panel.hide()


func _resume_game() -> void:
	get_tree().paused = false
	_menu.hide()
	_dim.hide()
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


func _toggle_mute() -> void:
	var master_bus := AudioServer.get_bus_index("Master")
	if master_bus >= 0:
		var muted := not AudioServer.is_bus_mute(master_bus)
		AudioServer.set_bus_mute(master_bus, muted)
		_sound_button.texture_normal = SOUND_OFF if muted else SOUND_ON


func _set_fullscreen(enabled: bool) -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if enabled else DisplayServer.WINDOW_MODE_WINDOWED)


func show_victory() -> void:
	if _victory_shown:
		return
	_victory_shown = true
	get_tree().paused = true
	_pause_button.hide()
	_dim.show()
	_menu.show()
	_pause_panel.hide()
	_settings_panel.hide()
	_victory_panel.show()
	if is_instance_valid(_victory_audio) and _victory_audio.stream != null:
		_victory_audio.play()


func _replay_level() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _choose_again() -> void:
	get_tree().paused = false
	GameManager.change_scene_unpaused("res://Scenes/CharacterSelect.tscn")


func _exit_to_menu() -> void:
	get_tree().paused = false
	GameManager.change_scene_unpaused("res://Scenes/MainMenu.tscn")
