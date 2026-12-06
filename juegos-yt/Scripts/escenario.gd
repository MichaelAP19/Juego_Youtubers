extends Node2D

const CITY_ART := {
	"city1": "res://Assets/Escenario/PNG/City1/Bright/City1.png",
	"city2": "res://Assets/Escenario/PNG/City2/Bright/City2.png",
	"city3": "res://Assets/Escenario/PNG/City3/Bright/City3.png",
	"city4": "res://Assets/Escenario/PNG/City4/Bright/City4.png"
}

@onready var sfx_victory: AudioStreamPlayer = $SfxVictory
@onready var pause_ui: CanvasLayer = $PauseUI


func _ready() -> void:
	sfx_victory.process_mode = Node.PROCESS_MODE_ALWAYS
	_apply_selected_city()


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
		_fit_background_width(background, camera)
		get_viewport().size_changed.connect(_fit_background_width.bind(background, camera))


func _fit_background_width(background: Sprite2D, camera: Camera2D) -> void:
	if not is_instance_valid(background) or not is_instance_valid(camera) or background.texture == null:
		return
	var visible_world_width := get_viewport_rect().size.x / camera.zoom.x
	background.scale.x = maxf(0.6, visible_world_width / background.texture.get_width())


func show_victory() -> void:
	pause_ui.show_victory()
