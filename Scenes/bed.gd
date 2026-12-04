extends Button


signal harvested

enum BedState {EMPTY, GROWING, READY}

var bed_state:=BedState.EMPTY

func _ready():
	text="Empty Soil"
	pressed.connect(_on_bed_pressed)
func _on_bed_pressed():
	match bed_state:
		BedState.EMPTY:
			grow_carrot()
		BedState.READY:
			bed_state=BedState.EMPTY
			text="Empty Soil"
			harvested.emit()
func grow_carrot():
	bed_state=BedState.GROWING
	disabled=true
	text="Seed Planted!"
	await get_tree().create_timer(2.0).timeout
	text="A Sprout!"
	await get_tree().create_timer(2.0).timeout
	bed_state=BedState.READY
	text="Ripe carrot\nclick to harvest!"
	disabled=false
