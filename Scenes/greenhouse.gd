extends Control


const CARROT_PRICE:=3
const GardenBed=preload("res://Scenes/bed.gd")
const FIRST_BED_PRICE:=15
const PRICE_MULTI:=1.5
const MAX_BEDS:=16

@onready var inventory_label=$InventoryLabel
@onready var beds=$Beds
@onready var order_label=$OrderLabel
@onready var sell=$Sell
@onready var shop_button=$ShopButton
@onready var shop_panel=$ShopPanel
@onready var buy_bed=$ShopPanel/BuyBed

var beds_owned:=1
var carrots:=0
var coins:=0

func _ready():
	for i in range(beds.get_child_count()):
		var garden_bed:GardenBed=beds.get_child(i)
		garden_bed.harvested.connect(_on_carrot_harvested)
		garden_bed.visible=i<beds_owned
	shop_panel.hide()
	shop_button.pressed.connect(_on_shop_pressed)
	sell.pressed.connect(_on_sell_pressed)
	order_label.text="Baker's order: 1 carrot for %d coins" % CARROT_PRICE
	sell.text="Deliver 1 carrot."
	buy_bed.pressed.connect(_on_buy_bed_pressed)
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
	if beds_owned>=mini(MAX_BEDS,beds.get_child_count()):
		buy_bed.text="All beds purchased!"
		buy_bed.disabled=true
	else:
		var price=get_bed_price()
		buy_bed.text="Buy bed %d - %d coins"%[beds_owned+1, price]
		buy_bed.disabled=coins<price
func _on_shop_pressed():
	shop_panel.visible=not shop_panel.visible
func _on_carrot_harvested():
	carrots+=1
	update_inventory()
func _on_buy_bed_pressed():
	var limit:=mini(MAX_BEDS,beds.get_child_count())
	if beds_owned>=limit:
		return
	var price=get_bed_price()
	if coins<price:
		return
	coins-=price
	beds.get_child(beds_owned).show()
	beds_owned+=1
	update_inventory()
func get_bed_price():
	return ceili(FIRST_BED_PRICE*pow(PRICE_MULTI,beds_owned-1))
