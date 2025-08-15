extends Control

@onready var name_label: Label = $PContainer/Margin/VBox/ItemName
@onready var slider_container: HBoxContainer = $PContainer/Margin/VBox/SliderContainer
@onready var amount_slider: HSlider = $PContainer/Margin/VBox/SliderContainer/AmountSlider
@onready var label: Label = $PContainer/Margin/VBox/CostText

var gui
var shop_mode_is_buying : bool
var item_data : ItemData
var stack_size : int
var slider_value : float = 1.0

func _ready() -> void:
	name_label.text = item_data.name
	if stack_size == 1:
		slider_container.visible = false
		if shop_mode_is_buying:
			label.text = "Buy for: " + str(item_data.value) + "?"
		else:
			label.text = "Sell for: " + str(item_data.value) + "?"
	else:
		if shop_mode_is_buying:
			label.text = "Buy 1 for: " + str(item_data.value) + "?"
		else:
			label.text = "Sell 1 for: " + str(item_data.value) + "?"
		amount_slider.max_value = stack_size

func init(_shop_mode : bool, _item_data : ItemData, _stack_size: int, g : CanvasLayer) -> void:
	shop_mode_is_buying = _shop_mode
	item_data = _item_data
	stack_size = _stack_size
	gui = g

func _on_amount_slider_value_changed(value: float) -> void:
	var total_price : int = int(value) * item_data.value
	if shop_mode_is_buying:
		label.text = "Buy " + str(int(value)) + " for: " + str(total_price) + "?"
		if gui.shop_ui.player.inv.gold < total_price:
			label.set("theme_override_colors/font_color","Red")
		else:
			label.set("theme_override_colors/font_color","White")
	else:
		label.text = "Sell " + str(int(value)) + " for: " + str(total_price) + "?"
		if gui.shop_ui.npc.inv.gold < total_price:
			label.set("theme_override_colors/font_color","Red")
		else:
			label.set("theme_override_colors/font_color","White")
	slider_value = value

func _on_yes_pressed() -> void:
	var new_slot = SlotData.new()
	new_slot.item_data = item_data
	new_slot.quantity = int(slider_value)
	if gui.shop_ui.check_if_enough_gold(shop_mode_is_buying, int(slider_value) * item_data.value):
		var total_price : int
		if shop_mode_is_buying:
			var remaining_stack = gui.main_gui.add_item(new_slot)
			if remaining_stack != int(slider_value):
				total_price = (int(slider_value) - remaining_stack) * item_data.value
				gui.shop_ui.update_gold(shop_mode_is_buying, total_price)
				get_parent().take_from_stack(int(slider_value) - remaining_stack)
				queue_free()
			else:
				gui.notifications.add_message("No room in inventory", 4, "Red")
		else: # Selling
			total_price = int(slider_value) * item_data.value
			gui.shop_ui.add_item(new_slot)
			gui.main_gui.remove_item(new_slot)
			gui.shop_ui.update_gold(shop_mode_is_buying, total_price)
			get_parent().update()
			queue_free()
	else:
		gui.notifications.add_message("Not enough gold", 4, "Red")

func _on_cancel_pressed() -> void:
	queue_free()

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.is_pressed():
		queue_free()

func _on_reduce_pressed() -> void:
	if slider_value > 1:
		amount_slider.value = slider_value - 1

func _on_increase_pressed() -> void:
	if slider_value < stack_size:
		amount_slider.value = slider_value + 1
