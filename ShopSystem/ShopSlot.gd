extends PanelContainer

class_name ShopSlot

signal slot_clicked(slot : ItemSlot, index : int, button : int)

@onready var selected_color: ColorRect = $SelectedColor
@onready var icon: TextureRect = $MarginContainer/Icon
@onready var label: Label = $LabelContainer/Label

@export var slot_type : Enums.SlotType
@export var slot_data : SlotData

func _ready() -> void:
	update()

func init(data : SlotData) -> void:
	slot_data = data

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

func take_from_stack(n : int) -> void:
	if slot_data.quantity - n == 0:
		queue_free()
	elif slot_data.quantity - n > 0:
		slot_data.quantity -= n
		update()
	else:
		push_error("math miscalc in take_from_stack (shopslot)")

func clear_data() -> void:
	slot_data = null
	update()

func check_remaining_stack(stack_size : int, gui : CanvasLayer): # updates stack price text
	if slot_data.quantity - stack_size == 0:
		gui.shop_ui.check_if_empty()
		get_parent().queue_free()
	else:
		slot_data.quantity -= stack_size
		get_parent().get_child(1).text = str(slot_data.item_data.value)
		update()

func _on_gui_input(event):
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
