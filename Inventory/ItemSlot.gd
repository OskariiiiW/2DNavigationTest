extends PanelContainer

class_name ItemSlot

signal slot_clicked(slot : ItemSlot, index : int, button : int)

@onready var selected_color: ColorRect = $SelectedColor
@onready var icon: TextureRect = $MarginContainer/Icon
@onready var label: Label = $LabelContainer/Label

@export var slot_type : Enums.SlotType
@export var slot_data : SlotData

var is_external : bool

func can_merge_with(other_slot_data : SlotData) -> bool:
	if slot_data:
		print(slot_data.item_data.name, " ", other_slot_data.item_data.name)
		return slot_data.item_data == other_slot_data.item_data \
		and slot_data.item_data.is_stackable \
		and slot_data.quantity < slot_data.MAX_STACK_SIZE
	else:
		return true

#func can_fully_merge_withNotUsed(other_slot_data : SlotData) -> bool: # ToDelete
#	if slot_data:
#		return slot_data.can_fully_merge_with(other_slot_data)
#	else:
#		return true

func fully_merge_with(other_slot_data : SlotData) -> void:
	if slot_data:
		slot_data.fully_merge_with(other_slot_data)
		update()

func merge_with(other_slot_data : SlotData) -> int:
	var overflow : int = 0
	if slot_data:
		slot_data.quantity += other_slot_data.quantity
		if slot_data.quantity > slot_data.MAX_STACK_SIZE:
			overflow = slot_data.quantity - slot_data.MAX_STACK_SIZE
			slot_data.quantity = slot_data.MAX_STACK_SIZE
	else:
		slot_data = other_slot_data
	update()
	return overflow

func create_single_slot_data() -> SlotData:
	var new_slot_data = slot_data.duplicate()
	new_slot_data.quantity = 1
	slot_data.quantity -= 1
	update()
	return new_slot_data

func update() -> void:
	if slot_data:
		icon.texture = slot_data.item_data.icon
		label.text = str(slot_data.quantity)
		if slot_data.quantity > 1:
			label.show()
		else:
			label.hide()
	else:
		icon.texture = null
		label.hide()

func clear_data() -> void:
	slot_data = null
	update()

func _on_gui_input(event) -> void:
	if event is InputEventMouseButton \
		and (event.button_index == MOUSE_BUTTON_LEFT \
		or event.button_index == MOUSE_BUTTON_RIGHT) \
		and event.is_pressed():
			slot_clicked.emit(self, get_index(), event.button_index)

func _make_custom_tooltip(_for_text: String):# -> Object:
	if slot_data:
		var tooltip = preload("res://Inventory/Tooltip.tscn").instantiate()
		tooltip.init(slot_data.item_data)
		return tooltip
