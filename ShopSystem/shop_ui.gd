extends Control

var shop_slot = preload("res://ShopSystem/ShopSlot.tscn")

@onready var current_shop_mode: Button = $Panel/HBox/ItemsContainer/Margin/VBox/SwitchButton
@onready var npc_name: Label = $Panel/HBox/NpcInfo/Margin/VBox/NpcName
@onready var npc_img: TextureRect = $Panel/HBox/NpcInfo/Margin/VBox/NpcImg
@onready var npc_relation: Label = $Panel/HBox/NpcInfo/Margin/VBox/NpcRelation
@onready var discount: Label = $Panel/HBox/NpcInfo/Margin/VBox/Discount
@onready var p_gold: Label = $Panel/HBox/ItemsContainer/Margin/VBox/HBox2/PGold
@onready var n_gold: Label = $Panel/HBox/NpcInfo/Margin/HBox/NGold
@onready var nothing_to_sell: Label = $Panel/HBox/ItemsContainer/Margin/NothingToSell
@onready var slot_parent: GridContainer = $Panel/HBox/ItemsContainer/Margin/VBox/Scroll/SlotParent

var player : Player
var npc : NPC
var shop_mode_is_buying : bool = true

#TODO - when selling, only show items npc is interested in (filter array items)

func init(p : Player, n : NPC) -> void:
	player = p
	npc = n
	if npc.inv:
		fill_slots()
		player.set_state(Enums.State.DIALOGUE)
		self.show()
	else:
		print("NPC has no inv (shop_ui)")
	p_gold.text = str(player.inv.gold)
	n_gold.text = str(npc.inv.gold)

func add_item(item : SlotData) -> void:
	npc.inv.add_item(item)

func fill_slots() -> void:
	if shop_mode_is_buying:
		create_slots(npc.inv)
	else:
		create_slots(player.inv)

func create_slots(inv : InventoryData) -> void:
	for i in inv.slot_datas:
		if i:
			if i.item_data:
				var new_slot : ShopSlot = shop_slot.instantiate()
				new_slot.init(i)
				new_slot.slot_clicked.connect(on_slot_clicked)
				var vbox = VBoxContainer.new()
				var price_label = Label.new()
				price_label.text = str(i.item_data.value)
				price_label.clip_text = true
				price_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				if shop_mode_is_buying:
					if i.item_data.value > player.inv.gold: # Turns price red if doesnt have enough gold
						price_label.set("theme_override_colors/font_color","Red")
				else:
					if i.item_data.value > npc.inv.gold:
						price_label.set("theme_override_colors/font_color","Red")
				vbox.add_child(new_slot)
				vbox.add_child(price_label)
				slot_parent.add_child(vbox)

func check_if_enough_gold(is_player : bool, amount : int) -> bool:
	if is_player:
		if player.inv.gold >= amount:
			return true
	else:
		if npc.inv.gold >= amount:
			return true
	return false

func update_gold(is_buy : bool, amount : int) -> void:
	if is_buy:
		player.inv.gold -= amount
		npc.inv.gold += amount
	else:
		player.inv.gold += amount
		npc.inv.gold -= amount
	p_gold.text = str(player.inv.gold)
	n_gold.text = str(npc.inv.gold)
	update_item_cost_color()

func update_item_cost_color():
	for i in slot_parent.get_child_count():
		var cost = int(slot_parent.get_child(i).get_child(1).text) # deleted slots count as children
		if shop_mode_is_buying:
			if cost > player.inv.gold: # Turns price red if doesnt have enough gold
				slot_parent.get_child(i).get_child(1).set("theme_override_colors/font_color","Red")
		else:
			if cost > npc.inv.gold:
				slot_parent.get_child(i).get_child(1).set("theme_override_colors/font_color","Red")

func save_npc_inv() -> void:
	if shop_mode_is_buying:
		var new_inv = InventoryData.new()
		for i in slot_parent.get_children():
			if i.get_child(0) is ShopSlot:
				if i.get_child(0).slot_data:
					var new_slot = SlotData.new()
					new_slot = i.get_child(0).slot_data
					print(new_slot.item_data.name)
					new_inv.slot_datas.append(new_slot)
					new_inv.gold = npc.inv.gold
		npc.inv = new_inv

func on_slot_clicked(slot : ShopSlot, index : int, button : int) -> void:
	print("shop slot clicked, index useless?? ", index)
	if button == 1: # left mouse button
		var shop_confirm = load("res://ShopSystem/shop_action_confirm.tscn")
		var confirm = shop_confirm.instantiate()
		confirm.init(shop_mode_is_buying, slot.slot_data.item_data, slot.slot_data.quantity, player.gui)
		slot.add_child(confirm)
	elif button == 2: # right mouse button
		#TODO? show more info
		pass

func _on_switch_button_pressed() -> void:
	if shop_mode_is_buying:
		save_npc_inv()
		shop_mode_is_buying = false
		current_shop_mode.text = "Selling"
	else:
		shop_mode_is_buying = true
		current_shop_mode.text = "Buying"
	for i in slot_parent.get_children():
		i.free()
	fill_slots()

func _on_exit_pressed() -> void:
	save_npc_inv()
	for i in slot_parent.get_children():
		i.free()
	self.hide()
	player.gui.close_gui()
	player = null
	npc = null
