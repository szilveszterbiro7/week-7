extends Control


func _ready():
	$PlayAgain.pressed.connect(_on_again_pressed)
	$MainMenu.pressed.connect(_on_menu_pressed)
func _on_again_pressed():
	get_tree().change_scene_to_file("res://Scenes/greenhouse.tscn")
func _on_menu_pressed():
	get_tree().change_scene_to_file("res://Scenes/main_meu.tscn")
