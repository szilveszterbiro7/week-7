extends Panel


signal back_pressed

@onready var pot=$Pot
@onready var plates=$Plates
@onready var back_button=$BackButton
@onready var rolls=$Rolls
@onready var pie=$Pie

func _ready():
	back_button.pressed.connect(hide)
func open_table(has_cabbage:bool, orders_completed:int, beds_owned:int):
	pot.visible=has_cabbage
	rolls.visible=beds_owned>=2
	pie.visible=beds_owned>=5
	for i in range(plates.get_child_count()):
		plates.get_child(i).visible=orders_completed>=(i+1)*2
	show()
	back_button.grab_focus()
