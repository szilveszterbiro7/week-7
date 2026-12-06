extends Panel


signal back_pressed

@onready var pot=$Pot
@onready var plates=$Plates
@onready var back_button=$BackButton
@onready var rolls=$Rolls
@onready var pie=$Pie
@onready var checklist=$Checklist

func _ready():
	back_button.pressed.connect(hide)
func open_table(has_cabbage:bool, orders_completed:int, beds_owned:int):
	pot.visible=has_cabbage
	rolls.visible=beds_owned>=5
	pie.visible=beds_owned>=10
	var plate_count:=mini(floori(orders_completed/3),10)
	for i in range(plates.get_child_count()):
		plates.get_child(i).visible=i<plate_count
	checklist.text="Tonight's Supper\n"
	checklist.text+="Plates set: %d/10\n"%plate_count
	if plate_count==10:
		checklist.text+="All 10 plates are set!\n"
	else:
		var orders_left:=3-orders_completed%3
		if orders_left==1:
			checklist.text+="Next plate in 1 deivery.\n"
		else:
			checklist.text+="Next plate in %d deliveries.\n"%orders_left
	if rolls.visible:
		checklist.text+="Rolls: On the table\n"
	else:
		checklist.text+="Rolls: Buy 4 extra garden beds\n"
	if pot.visible:
		checklist.text+="Cabbage soup: On the table\n"
	else:
		checklist.text+="Cabbage soup: Buy cabbage seeds\n"
	if pie.visible:
		checklist.text+="Carrot Pie: On the table"
	else:
		checklist.text+="Carrot Pie: Own 10 garden beds"
	show()
	back_button.grab_focus()
