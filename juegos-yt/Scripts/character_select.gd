extends Control

const CHARACTER_DATA := [
	{"id": "pink_monster", "name": "Pinky Monster", "folder": "1 Pink_Monster", "prefix": "Pink_Monster"},
	{"id": "dude_monster", "name": "Dude Monster", "folder": "3 Dude_Monster", "prefix": "Dude_Monster"}
]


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
	layout.add_theme_constant_override("separation", 24)
	center.add_child(layout)
	var title := Label.new()
	title.text = "Selecciona tu personaje"
	title.add_theme_font_size_override("font_size", 28)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(title)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 32)
	layout.add_child(row)
	for character in CHARACTER_DATA:
		var card := VBoxContainer.new()
		card.add_theme_constant_override("separation", 12)
		row.add_child(card)
		var preview := TextureRect.new()
		preview.custom_minimum_size = Vector2(144, 144)
		preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		preview.texture = _make_idle_preview(character)
		card.add_child(preview)
		var choose := Button.new()
		choose.text = character.name
		choose.custom_minimum_size = Vector2(220, 48)
		card.add_child(choose)
		choose.pressed.connect(_select_character.bind(character.id))
	var back := Button.new()
	back.text = "Volver al menú"
	back.custom_minimum_size = Vector2(220, 44)
	layout.add_child(back)
	back.pressed.connect(func(): GameManager.change_scene_unpaused("res://Scenes/MainMenu.tscn"))


func _make_idle_preview(character: Dictionary) -> AtlasTexture:
	var atlas := load("res://Assets/Sprites-primerprueba/%s/%s_Idle_4.png" % [character.folder, character.prefix]) as Texture2D
	var frame := AtlasTexture.new()
	frame.atlas = atlas
	frame.region = Rect2(0, 0, 32, 32)
	return frame


func _select_character(character_id: String) -> void:
	GameManager.selected_character = character_id
	GameManager.change_scene_unpaused("res://Scenes/CitySelect.tscn")
