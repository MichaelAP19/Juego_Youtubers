extends Control


func _ready() -> void:
	$Content/Cities/City1/ChooseButton.pressed.connect(_select_city.bind("city1"))
	$Content/Cities/City2/ChooseButton.pressed.connect(_select_city.bind("city2"))
	$Content/Cities/City3/ChooseButton.pressed.connect(_select_city.bind("city3"))
	$Content/Cities/City4/ChooseButton.pressed.connect(_select_city.bind("city4"))
	$Content/BackButton.pressed.connect(func(): GameManager.change_scene_unpaused("res://Scenes/CharacterSelect.tscn"))


func _select_city(city_id: String) -> void:
	GameManager.selected_city = city_id
	GameManager.change_scene_unpaused("res://Scenes/escenario.tscn")
