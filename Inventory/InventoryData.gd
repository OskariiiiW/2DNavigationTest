extends Resource

class_name InventoryData

@export var gold : int
@export var slot_datas : Array[SlotData]

func add_item(item : SlotData) -> int:
	var counter : int = item.quantity
	for i in slot_datas:
		if counter > 0:
			if i:
				if i.item_data == item.item_data and i.quantity + item.quantity <= 99:
					i.quantity += item.quantity
					counter = 0
					break
				elif i.item_data == item.item_data:
					var diff = SlotData.MAX_STACK_SIZE - i.quantity
					i.quantity += diff
					counter -= diff
		else:
			print("code might not ever reach here (inv_data)")
			break
	if counter > 0:
		slot_datas.append(item)
	
	if counter > 0:
		for i in slot_datas: # fills a slot that is empty
			if !i:
				i = item
				break
	
	return counter

func remove_item(item : SlotData) -> void:
	print(item.item_data.name)

func has_item(item : SlotData) -> bool:
	var counter : int = 0
	for i in slot_datas: # counts how many same items exist
		if i:
			if i.item_data == item.item_data:
				for x in range(i.quantity):
					counter += 1
	print(counter, " ", item.quantity)
	if counter >= item.quantity:
		remove_item(item)
		return true
	else:
		return false
