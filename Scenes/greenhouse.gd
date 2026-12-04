extends Control


const CARROT_PRICE:=3
const GardenBed=preload("res://Scenes/bed.gd")
const BED_PRICE:=3

@onready var inventory_label: Label=$InventoryLabel
@onready var bed: GardenBed=$Bed
@onready var order_label:Label=$OrderLabel
@onready var sell:Button=$Sell
@onready var shop_button:Button=$ShopButton
@onready var shop_panel:Panel=$ShopPanel
@onready var bed2:GardenBed=$Bed2
@onready var buy_bed:Button=$ShopPanel/BuyBed
var carrots:=0
var coins:=0

func _ready():
	shop_panel.hide()
	shop_button.pressed.connect(_on_shop_pressed)
	sell.pressed.connect(_on_sell_pressed)
	order_label.text="Baker's order: 1 carrot for %d coins" % CARROT_PRICE
	sell.text="Deliver 1 carrot."
	bed.harvested.connect(_on_carrot_harvested)
	bed2.harvested.connect(_on_carrot_harvested)
	buy_bed.pressed.connect(_on_buy_bed_pressed)
	bed2.hide()
	update_inventory()

func _on_sell_pressed():
	if carrots<1:
		return
	carrots-=1
	coins+=CARROT_PRICE
	update_inventory()
func update_inventory():
	inventory_label.text="Carrots: %d    Coins: %d"%[carrots, coins]
	sell.disabled=carrots<1
	buy_bed.disabled=coins<BED_PRICE or bed2.visible
func _on_shop_pressed():
	shop_panel.visible=not shop_panel.visible
func _on_carrot_harvested():
	carrots+=1
	update_inventory()
func _on_buy_bed_pressed():
	if coins<BED_PRICE or bed2.visible:
		return
	coins-=BED_PRICE
	bed2.show()
	buy_bed.text="Bed purchased!"
	update_inventory()
