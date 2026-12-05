extends Control

const CITY_IDS := ["city1", "city2", "city3", "city4"]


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
	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 18)
	center.add_child(layout)
	var title := Label.new()
	title.text = "Selecciona una ciudad"
	title.add_theme_font_size_override("font_size", 28)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(title)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 12)
	layout.add_child(grid)
	for city_id in CITY_IDS:
		var city_folder: String = "City" + city_id.trim_prefix("city")
		var card := VBoxContainer.new()
		card.add_theme_constant_override("separation", 4)
		grid.add_child(card)
		var preview := TextureRect.new()
		preview.custom_minimum_size = Vector2(160, 74)
		preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		preview.texture = load("res://Assets/Escenario/PNG/%s/Bright/%s.png" % [city_folder, city_folder])
		card.add_child(preview)
		var choose := Button.new()
		choose.text = GameManager.CITY_NAMES[city_id]
		choose.custom_minimum_size = Vector2(160, 36)
		card.add_child(choose)
		choose.pressed.connect(_select_city.bind(city_id))
	var back := Button.new()
	back.text = "Volver a personajes"
	back.custom_minimum_size = Vector2(200, 38)
	layout.add_child(back)
	back.pressed.connect(func(): GameManager.change_scene_unpaused("res://Scenes/CharacterSelect.tscn"))


func _select_city(city_id: String) -> void:
	GameManager.selected_city = city_id
	GameManager.change_scene_unpaused("res://Scenes/escenario.tscn")
