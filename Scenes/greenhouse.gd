extends Control

enum BedState {EMPTY, GROWING, READY}

const CARROT_PRICE:=3

@onready var inventory_label: Label=$InventoryLabel
@onready var bed: Button=$Bed
@onready var order_label:Label=$OrderLabel
@onready var sell:Button=$Sell

var bed_state:=BedState.EMPTY
var carrots:=0
var coins:=0

func _ready():
	bed.pressed.connect(_on_bed_pressed)
	sell.pressed.connect(_on_sell_pressed)
	bed.text="Empty Soil"
	order_label.text="Baker's order: 1 carrot for %d coins" % CARROT_PRICE
	sell.text="Deliver 1 carrot."
	update_inventory()
func _on_bed_pressed():
	match bed_state:
		BedState.EMPTY:
			grow_carrot()
		BedState.READY:
			carrots+=1
			bed_state=BedState.EMPTY
			bed.text="Empty Soil"
			update_inventory()
func grow_carrot():
	bed_state=BedState.GROWING
	bed.disabled=true
	bed.text="Seed Planted!"
	await get_tree().create_timer(2.0).timeout
	bed.text="A sprout!"
	await get_tree().create_timer(2.0).timeout
	bed_state=BedState.READY
	bed.text="Ripe carrot\nclick to harvest!"
	bed.disabled=false
func _on_sell_pressed():
	if carrots<1:
		return
	carrots-=1
	coins+=CARROT_PRICE
	update_inventory()
func update_inventory():
	inventory_label.text="Carrots: %d    Coins: %d"%[carrots, coins]
	sell.disabled=carrots<1
