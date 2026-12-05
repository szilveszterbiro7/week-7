extends Button


signal harvested(crop)
signal plant_requested

enum BedState {EMPTY, GROWING, READY}

var bed_state:=BedState.EMPTY
var planted_crop:=""

func _ready():
	text="Empty Soil"
	pressed.connect(_on_bed_pressed)
func _on_bed_pressed():
	match bed_state:
		BedState.EMPTY:
			plant_requested.emit()
		BedState.READY:
			bed_state=BedState.EMPTY
			text="Empty Soil"
			harvested.emit(planted_crop)
func plant(crop:String):
	planted_crop=crop
	bed_state=BedState.GROWING
	disabled=true
	text=crop+" planted!"
	var stage_time:=2
	if crop=="Cabbage":
		stage_time=4
	await get_tree().create_timer(stage_time).timeout
	text=crop+" sprout!"
	await get_tree().create_timer(stage_time).timeout
	bed_state=BedState.READY
	text="Ripe "+crop.to_lower()+"\nClick to harvest!"
	disabled=false
