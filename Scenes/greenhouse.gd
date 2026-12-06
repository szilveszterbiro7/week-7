extends Control


const CARROT_PRICE:=2
const GardenBed=preload("res://Scenes/bed.gd")
const FIRST_BED_PRICE:=10
const PRICE_MULTI:=1.5
const MAX_BEDS:=16
const CABBAGE_PACK_PRICE:=10
const CABBAGE_PRICE:=5

@onready var inventory_label=$InventoryLabel
@onready var beds=$Beds
@onready var order_label=$OrderLabel
@onready var sell=$Sell
@onready var shop_button=$ShopButton
@onready var shop_panel=$ShopPanel
@onready var buy_bed=$ShopPanel/BuyBed
@onready var buy_cabbage=$ShopPanel/BuyCabbage
@onready var crop_button=$CropButton
@onready var order_progress=$OrderProgress
@onready var cutscene=$Cutscene
@onready var dialogue_text=$Cutscene/DialoguePanel/DialogueText
@onready var continue_button=$Cutscene/DialoguePanel/ContinueButton
@onready var time_label=$TimeLabel
@onready var loss_title=$Cutscene/LossTitle
@onready var table_button=$TableButton
@onready var table_panel=$TablePanel

var beds_owned:=1
var carrots:=0
var coins:=0
var order_carrots:=1
var order_cabbages:=0
var cabbage_seeds:=0
var selected_crop:="Carrot"
var cabbages:=0
var game_started:=false
var bought_cabbage:=false
var time_left:=0.0
var game_over:=false
var orders_completed:=0

func _ready():
	for i in range(beds.get_child_count()):
		var garden_bed:GardenBed=beds.get_child(i)
		garden_bed.plant_requested.connect(_on_plant_requested.bind(garden_bed))
		garden_bed.harvested.connect(_on_crop_harvested)
		garden_bed.visible=i<beds_owned
	shop_panel.hide()
	shop_button.pressed.connect(_on_shop_pressed)
	crop_button.pressed.connect(_on_crop_button_pressed)
	sell.pressed.connect(_on_sell_pressed)
	sell.text="Deliver order."
	new_order()
	buy_bed.pressed.connect(_on_buy_bed_pressed)
	buy_cabbage.text="10 cabbage seeds - %d coins"%CABBAGE_PACK_PRICE
	buy_cabbage.pressed.connect(_on_buy_cabbage_pressed)
	update_inventory()
	continue_button.pressed.connect(_on_continue_pressed)
	show_cutscene("Everyone’s bringing a chair tonight. I promised I’d bring the food.\nCould you pull a carrot for my first batch of rolls?", "Let's bake!")
	table_panel.hide()
	table_button.pressed.connect(_on_table_pressed)
func _on_sell_pressed():
	if game_over:
		return
	if carrots<order_carrots or cabbages<order_cabbages:
		return
	carrots-=order_carrots
	cabbages-=order_cabbages
	coins+=order_carrots*CARROT_PRICE+order_cabbages*CABBAGE_PRICE
	orders_completed+=1
	if check_win():
		return
	new_order()
	update_inventory()
func update_inventory():
	inventory_label.text="Carrots: %d    Cabbages: %d    Coins: %d    Cabbage seeds: %d"%[carrots, cabbages, coins, cabbage_seeds]
	crop_button.text="Planting: "+selected_crop
	crop_button.disabled=cabbage_seeds==0
	buy_cabbage.disabled=coins<CABBAGE_PACK_PRICE
	sell.disabled=carrots<order_carrots or cabbages<order_cabbages
	var progress:=""
	if order_carrots>0:
		progress="Carrots: %d/%d"%[mini(carrots,order_carrots), order_carrots]
	if order_cabbages>0:
		if order_carrots>0:
			progress+="   "
		progress+="Cabbages: %d/%d"%[mini(cabbages, order_cabbages), order_cabbages]
	order_progress.text=progress
	if beds_owned>=mini(MAX_BEDS,beds.get_child_count()):
		buy_bed.text="All beds purchased!"
		buy_bed.disabled=true
	else:
		var price=get_bed_price()
		buy_bed.text="Buy bed %d - %d coins"%[beds_owned+1, price]
		buy_bed.disabled=coins<price
func _on_shop_pressed():
	shop_panel.visible=not shop_panel.visible
func _on_crop_button_pressed():
	if selected_crop=="Carrot":
		if cabbage_seeds==0:
			return
		selected_crop="Cabbage"
	else:
		selected_crop="Carrot"
	update_inventory()
func _on_plant_requested(garden_bed:GardenBed):
	garden_bed.plant(selected_crop)
	if selected_crop=="Cabbage":
		cabbage_seeds-=1
		if cabbage_seeds==0:
			selected_crop="Carrot"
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
	if check_win():
		return
	update_inventory()
	if beds_owned==2:
		shop_panel.hide()
		show_cutscene("A second garden bed! Then we can invite the folks at the\nend of the lane too. The first tray of rolls is in the oven.", "Back to the farm")
	elif beds_owned==5:
		shop_panel.hide()
		show_cutscene("Five garden beds! Rolls are ready! Right on the table!\nThey came out real tasty!", "Back to the farm")
	elif beds_owned==10:
		shop_panel.hide()
		show_cutscene("Ten garden beds! Remember that first carrot you grew?\nNow there's enough for a whole carrot pie. I saved you the first slice.", "Back to the farm")
func get_bed_price():
	return ceili(FIRST_BED_PRICE*pow(PRICE_MULTI,beds_owned-1))
func new_order():
	var amount:=1
	if beds_owned>=4:
		amount=randi_range(3,7)
	elif beds_owned>=2:
		amount=randi_range(2,5)
	order_carrots=amount
	order_cabbages=0
	if bought_cabbage:
		var cabbage_limit:=1
		if beds_owned>=4:
			cabbage_limit=3
		var order_type:=randi_range(1,3)
		if order_type==2:
			order_carrots=0
			order_cabbages=mini(1,cabbage_limit)
		elif order_type==3:
			order_cabbages=randi_range(1,cabbage_limit)
			order_carrots=maxi(1,amount-order_cabbages)
	var items:=""
	if order_carrots>0:
		items="%d carrot"%order_carrots
		if order_carrots>1:
			items+="s"
	if order_cabbages>0:
		if order_carrots>0:
			items+=" and "
		items+=" %d cabbage"%order_cabbages
		if order_cabbages>1:
			items+="s"
	var reward:=order_carrots*CARROT_PRICE+order_cabbages*CABBAGE_PRICE
	order_label.text="Baker's order: %s for %d coins"%[items, reward]
	time_left=10+order_carrots*5+order_cabbages*9
	time_label.text="Time left: %d s"%ceili(time_left)
func _on_buy_cabbage_pressed():
	if coins<CABBAGE_PACK_PRICE:
		return
	coins-=CABBAGE_PACK_PRICE
	cabbage_seeds+=10
	if not bought_cabbage:
		bought_cabbage=true
		if check_win():
			return
		shop_panel.hide()
		show_cutscene("Cabbage seeds! I'll fetch my biggest soup pot.\nLet me know when that first head of cabbage is ready.", "Back to the farm")
	update_inventory()
func _on_crop_harvested(crop:String):
	if crop=="Cabbage":
		cabbages+=1
	else:
		carrots+=1
	update_inventory()
func show_cutscene(message:String, button_text:String):
	dialogue_text.text=message
	continue_button.text=button_text
	cutscene.show()
	continue_button.grab_focus()
func _on_continue_pressed():
	if game_over:
		get_tree().reload_current_scene()
		return
	cutscene.hide()
	if not game_started:
		game_started=true
		new_order()
	update_inventory()
func _process(delta):
	if not game_started or game_over or cutscene.visible or table_panel.visible:
		return
	time_left=maxf(0.0,time_left-delta)
	time_label.text="Time left: %d s"%ceili(time_left)
	if time_left<=0:
		game_over=true
		shop_panel.hide()
		loss_title.show()
		show_cutscene("We missed the order, and the guests are arriving.\nShall we try the supper again?", "Try again")
func _on_table_pressed():
	table_panel.open_table(bought_cabbage, orders_completed,beds_owned)
func check_win():
	if orders_completed>=30 and beds_owned>=10 and bought_cabbage:
		get_tree().change_scene_to_file("res://Scenes/win_screen.tscn")
		return true
	return false
