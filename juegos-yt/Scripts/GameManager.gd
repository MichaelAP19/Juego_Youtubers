extends Node

var selected_character: String = "pink_monster"
var selected_city: String = "city1"

const CHARACTER_NAMES := {
	"pink_monster": "Pinky Monster",
	"dude_monster": "Dude Monster"
}

const CITY_NAMES := {
	"city1": "Ciudad 1",
	"city2": "Ciudad 2",
	"city3": "Ciudad 3",
	"city4": "Ciudad 4"
}


func change_scene_unpaused(scene_path: String) -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file(scene_path)
