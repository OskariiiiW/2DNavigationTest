extends StaticBody2D

class_name ItemContainer

@export var inventory_data : InventoryData

func interact(caller : Player):
	print("container interact")
	caller.gui.set_gui_state(1)
	caller.gui.main_gui.open_ext_inventory(self, inventory_data)

func set_inventory_data(new_data : InventoryData):
	inventory_data = new_data
