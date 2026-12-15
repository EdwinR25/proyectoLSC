extends Node

const LETTERS := preload("res://data/letters_all.tres")

var animation_list = []
var active_hand = "Hand"

func _ready() -> void:
	for letter in LETTERS.letters:
		animation_list.append("letra" + letter)

func _process(delta: float) -> void:
	pass

const SCENES := {
	"menu": "res://scenes/menus/main_menu.tscn",
	"library": "res://scenes/game_modes/library.tscn",
	"time_attack": "res://scenes/game_modes/time_attack.tscn"
}

func go_to(scene_id: String) -> void:
	get_tree().change_scene_to_file(SCENES[scene_id])
