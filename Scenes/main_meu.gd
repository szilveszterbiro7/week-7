extends Control


func _ready():
	$Play.pressed.connect(_on_play_pressed)
	$Exit.pressed.connect(_on_exit_pressed)
func _on_play_pressed():
	get_tree().change_scene_to_file("res://Scenes/greenhouse.tscn")
func _on_exit_pressed():
	get_tree().quit()
