extends Control

class_name MainGUI

const base_slot = preload("res://Inventory/ItemSlot.tscn")

@onready var inventory: HBoxContainer = $Margin/VBox/Margin/Inventory
@onready var ext_inv: GridContainer = $Margin/VBox/Margin/Inventory/ExtInv
@onready var inv: GridContainer = $Margin/VBox/Margin/Inventory/HBoxC/Inv
@onready var grabbed_slot: ItemSlot = $GrabbedSlot
@onready var right_click_menu: Panel = $RightClickMenu

var player_inv : InventoryData

var preview_slot : ItemSlot

var external_container_ref : ItemContainer

func add_item(item : SlotData) -> int: # returns int - quantity left
	var counter : int = item.quantity
	for i in inv.get_children():
		if i is ItemSlot and i.slot_data:
			if item.item_data == i.slot_data.item_data:
				if counter > 0:
					if counter + i.slot_data.quantity <= SlotData.MAX_STACK_SIZE:
						i.slot_data.quantity += counter
						counter = 0
					elif i.slot_data.quantity < SlotData.MAX_STACK_SIZE:
						var diff = SlotData.MAX_STACK_SIZE - i.slot_data.quantity
						i.slot_data.quantity += diff
						counter -= diff
					i.update()
	if counter > 0:
		for i in inv.get_children():
			if i is ItemSlot and !i.slot_data:
				if counter < SlotData.MAX_STACK_SIZE:
					i.slot_data = SlotData.new()
					i.slot_data.item_data = item.item_data
					i.slot_data.quantity = counter
				else:
					push_error("stack size bigger than max, gonna need more code (maingui)")
	if counter < 0:
		push_error("additem counter < 0 (maingui)")
	save_inventory()
	return counter

func remove_item(item : SlotData) -> void:
	var counter = item.quantity
	for i in inv.get_children():
		if counter > 0:
			if i is ItemSlot:
				if i.slot_data:
					if i.slot_data.item_data == item.item_data:
						if i.slot_data.quantity >= counter:
							i.slot_data.quantity -= counter
							if i.slot_data.quantity > 0:
								i.update()
							else:
								i.clear_data()
							counter = 0
						else:
							counter -= i.slot_data.quantity
							i.clear_data()
	save_inventory()

func item_check(item : SlotData) -> bool: # checks if item in inv and removes it, bool - was succesful
	var counter : int = 0
	for i in player_inv.slot_datas: # counts how many same items p has
		if i:
			if i.item_data == item.item_data:
				for x in range(i.quantity):
					counter += 1
	if counter >= item.quantity:
		remove_item(item)
		return true
	else:
		return false

func _physics_process(_delta: float) -> void:
	if grabbed_slot.visible:
		grabbed_slot.global_position = get_global_mouse_position() + Vector2(5, 5)

func close_inventory() -> void:
	right_click_menu.hide()
	self.hide()
	save_inventory()
	if ext_inv.visible == true:
		close_ext_inventory()

func reset_player_inventory() -> void:
	for i in inv.get_children():
		i.queue_free()
	if player_inv:
		for i in player_inv.slot_datas.size():
			var new_slot : ItemSlot = base_slot.instantiate()
			new_slot.slot_clicked.connect(on_slot_clicked)
			inv.add_child(new_slot)
			if player_inv.slot_datas[i]:
				if player_inv.slot_datas[i].item_data:
					new_slot.slot_data = player_inv.slot_datas[i]
					new_slot.update()
	else:
		push_error("Player inv data ref missing in GUI (maingui)")

func save_inventory() -> void: # for player inv only
	var new_inv_data = InventoryData.new()
	for i in inv.get_children():
		var new_slot_data = SlotData.new() # : SlotData
		if i is ItemSlot:
			new_slot_data = i.slot_data
		new_inv_data.slot_datas.append(new_slot_data)
	player_inv = new_inv_data

func close_ext_inventory() -> void:
	var new_inv_data = InventoryData.new()
	for i in ext_inv.get_children(): # saves ext inv data
		var new_slot_data : SlotData
		if i is ItemSlot:
			new_slot_data = i.slot_data
		new_inv_data.slot_datas.append(new_slot_data)
	external_container_ref.set_inventory_data(new_inv_data)
	for i in ext_inv.get_children(): # clears external inventory slots
		i.queue_free()
	external_container_ref = null
	ext_inv.hide()
	inv.columns = 9
	get_parent().player.set_state(Enums.State.IDLE)

func on_slot_clicked(slot : ItemSlot, index : int, button : int) -> void:
	print("going to use this index, future me??? (maingui)",index)
	if button == 1: # left mouse button
		if grabbed_slot.visible == false:
			if slot.slot_data: # stops being able to grab empty slots
				preview_slot = slot # could be replaced with the index???
				grabbed_slot.show()
				grabbed_slot.slot_data = preview_slot.slot_data
				grabbed_slot.slot_type = slot.slot_data.item_data.type #slot.slot_type
				grabbed_slot.update()
				slot.slot_data = null
				slot.update()
		else: # slot is already grabbed
			var overflow : int = 0 # how big of a stack was over the max stack size
			#if grabbed_slot.is_external:
			#	print("grabbed_slot.is_external missing?? (maingui)")
			#else:
			if slot.can_merge_with(grabbed_slot.slot_data):
				if slot.slot_type == grabbed_slot.slot_type or slot.slot_type == Enums.SlotType.MISC:
					overflow = slot.merge_with(grabbed_slot.slot_data)
					if overflow == 0: # 0 over -> fully merged stacks
						grabbed_slot.clear_data()
						grabbed_slot.hide()
					else:
						grabbed_slot.slot_data.quantity = overflow
						grabbed_slot.update()
					#else:
						#get_parent().add_message("Wrong slot type", 4, "Red")
			else: # if cannot merge - if slot has data
				if slot.slot_type == Enums.SlotType.MISC:
					var temp_data = slot.slot_data
					slot.slot_data = grabbed_slot.slot_data
					slot.update()
					grabbed_slot.slot_data = temp_data
					grabbed_slot.update()
					#else:
					#	get_parent().add_message("Wrong slot type", 4, "Red")
	elif button == 2: # right mouse button
		if grabbed_slot.visible and not slot.slot_data: # drops stack of 1
			if slot.slot_type == grabbed_slot.slot_type or slot.slot_type == Enums.SlotType.MISC:
				var new_slot_data = grabbed_slot.create_single_slot_data()
				if grabbed_slot.slot_data.quantity == 0:
					grabbed_slot.clear_data()
					grabbed_slot.hide()
				slot.slot_data = new_slot_data
				slot.update()
			#else:
			#	get_parent().add_message("Wrong slot type", 4, "Red")
		elif grabbed_slot.visible and slot.slot_data:
			if slot.can_merge_with(grabbed_slot.slot_data):
				slot.slot_data.quantity += 1
				grabbed_slot.slot_data.quantity -= 1
				if grabbed_slot.slot_data.quantity == 0:
					grabbed_slot.clear_data()
					grabbed_slot.hide()
				else:
					grabbed_slot.update()
				slot.update()
		elif not grabbed_slot.visible:
			#preview_slot = slot # could be replaced with the index???
			right_click_menu.show()
			right_click_menu.global_position = get_global_mouse_position() + Vector2(10, 10)

func open_ext_inventory(caller : ItemContainer, inc_inventory : InventoryData) -> void:
	if inc_inventory:
		external_container_ref = caller
		for i in inc_inventory.slot_datas.size():
			var new_slot : ItemSlot = base_slot.instantiate()
			new_slot.slot_clicked.connect(on_slot_clicked)
			ext_inv.add_child(new_slot)
			if inc_inventory.slot_datas[i]:
				if inc_inventory.slot_datas[i].item_data:
					new_slot.slot_data = inc_inventory.slot_datas[i]
					new_slot.is_external = true
					new_slot.update()
		ext_inv.show()
		inv.columns = 7
		self.show()
		get_parent().player.set_state(Enums.State.DIALOGUE)
	else:
		push_error("ext inv data missing (maingui)")

func _on_right_click_menu_action_pressed(action: int) -> void:
	if action == 0: 		# use
		print("TODO use")
		right_click_menu.hide()
	elif action == 1: 		# drop
		if preview_slot:
			if preview_slot.slot_data.quantity > 1:
				right_click_menu.set_drop_view(preview_slot.slot_data.quantity)
			else:
				print("TODO drooooop")
				# spawn item at player
				# nullify preview slot

func _on_right_click_menu_drop_amount_selected(amount_left: int) -> void:
	if amount_left > 0:
		preview_slot.slot_data.quantity = amount_left
		preview_slot.update()
	else:
		preview_slot.clear_data()
		preview_slot = null # possibly not needed

func _on_gui_input(event: InputEvent) -> void: # used for closing small menus
	if event is InputEventMouseButton \
		and (event.button_index == MOUSE_BUTTON_LEFT \
		or event.button_index == MOUSE_BUTTON_RIGHT) \
		and event.is_pressed():
			right_click_menu.hide()

func _on_gear_container_gear_slot_clicked(slot: ItemSlot, index: int, button: int) -> void:
	on_slot_clicked(slot, index, button)
	
