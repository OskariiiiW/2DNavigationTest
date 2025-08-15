extends Panel

signal action_pressed(action : int)
signal drop_amount_selected(amount_left : int)

@onready var normal_view: VBoxContainer = $MarginContainer/NormalView

@onready var drop_view: VBoxContainer = $MarginContainer/DropView
@onready var h_slider: HSlider = $MarginContainer/DropView/HSlider
@onready var label: Label = $MarginContainer/DropView/Label

func set_drop_view(stack : int):
	h_slider.max_value = stack
	h_slider.value = 1.0
	change_to_drop_view()

func change_to_drop_view():
	normal_view.hide()
	drop_view.show()

func change_to_normal_view():
	normal_view.show()
	drop_view.hide()

func _on_use_pressed() -> void:
	action_pressed.emit(0)

func _on_drop_pressed() -> void:
	action_pressed.emit(1)

func _on_h_slider_value_changed(value: float) -> void:
	label.text = str(roundi(value))

func _on_confirm_pressed() -> void:
	var amount_left = h_slider.max_value - h_slider.value
	drop_amount_selected.emit(amount_left)
	self.hide()
	change_to_drop_view()
