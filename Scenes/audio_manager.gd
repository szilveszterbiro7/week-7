extends Node


@onready var music=$BackgroundMusic
@onready var click=$Click

func _ready():
	music.play()
	get_tree().node_added.connect(_on_node_added)
func _on_node_added(node):
	if node is BaseButton:
		node.button_down.connect(play_click)
func play_click():
	click.play()
