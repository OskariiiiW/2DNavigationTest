extends Control

#var isDragging = false
#var movedToTop = false # dunno if even works
#var parent
#var offset
@onready var scroll: ScrollContainer = $VBox/Margin/Scroll
@onready var message_container: VBoxContainer = $VBox/Margin/Scroll/MessageContainer


var messages : Array[Message]
var current_tab : int = 0

# TODO - make window resizeable instead of movable

func add_message(content : String, type : int, color : String, dont_add : bool) -> void:
	var new_message = Message.new(content, type, color)
	if type == current_tab or current_tab == 0 or dont_add: # all
		var new_label = Label.new()
		new_label.text = content
		new_label.clip_text = true
		new_label.set("theme_override_font_sizes/font_size", 12)
		if color:
			new_label.set("theme_override_colors/font_color", color)
		message_container.add_child(new_label)
	if !dont_add:
		messages.append(new_message)
	# needs a check to see whether scrollbar was already at max
	#print(scroll.scroll_vertical, " ", message_container.get_child_count() * 18)
	#if scroll.scroll_vertical + 30 >= message_container.get_child_count() * 18: # problem at 0
	await get_tree().create_timer(0.01).timeout
	scroll.scroll_vertical = 21 * message_container.get_child_count() # 12px label height: 17px
	# needs a frame skip instead of timer to execute smoothly

func _on_tab_bar_tab_selected(tab: int) -> void:
	print("tab clicked ", tab)
	if tab == 0: # all
		for i in message_container.get_children():
			i.queue_free()
		for i in messages:
			add_message(i.content, i.type, i.color, true)
	else:
		for i in message_container.get_children():
			i.queue_free()
		for i in messages:
			if i.type == tab:
				add_message(i.content, i.type, i.color, true)
	current_tab = tab

#func _gui_input(event):
#	if event is InputEventMouseButton:
#		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
#			print("dragging----------------------- movable message box")
#			offset = get_local_mouse_position()
#			isDragging = true

#func _process(_delta): # UI drag
#	if isDragging:
#		if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
#			var pos = get_viewport().get_mouse_position() - offset;

#			if (parent != null):
#				pos -= parent.global_position

#				var _w = parent.size.x - size.x
#				var _h = parent.size.y - size.y

#				if (pos.x <= 0):
#					pos.x = 0
#				elif (pos.x > _w):
#					pos.x = _w

#				if (pos.y <= 0):
#					pos.y = 0
#				elif (pos.y > _h):
#					pos.y = _h
#			if !movedToTop && parent != null: # test
#				parent.move_child(self, parent.get_child_count())
#				movedToTop = true

#			position = pos
#		else:
#			isDragging = false
#			movedToTop = false
