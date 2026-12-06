extends Control


func _ready() -> void:
	$Content/Characters/PinkyCard/ChooseButton.pressed.connect(_select_character.bind("pink_monster"))
	$Content/Characters/DudeCard/ChooseButton.pressed.connect(_select_character.bind("dude_monster"))
	$Content/BackButton.pressed.connect(func(): GameManager.change_scene_unpaused("res://Scenes/MainMenu.tscn"))


func _select_character(character_id: String) -> void:
	GameManager.selected_character = character_id
	GameManager.change_scene_unpaused("res://Scenes/CitySelect.tscn")
