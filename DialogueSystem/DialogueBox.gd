extends Control

@onready var npc_image: TextureRect = $NPCImage
@onready var text_box_toggle: CheckButton = $TextBoxToggle
@onready var text_box: Control = $TextBox
@onready var npc_name: Label = $TextBox/TextContainer/Margin/VBox/NPCName
@onready var scroll: ScrollContainer = $TextBox/TextContainer/Margin/VBox/Scroll
@onready var npc_line: RichTextLabel = $TextBox/TextContainer/Margin/VBox/Scroll/ContentContainer/NPCLine
@onready var button_container: VBoxContainer = $TextBox/TextContainer/Margin/VBox/Scroll/ContentContainer/ButtonContainer
@onready var close_dialogue_button: Button = $TextBox/TextContainer/Margin/VBox/Scroll/ContentContainer/ButtonContainer/CloseDialogueButton
@onready var text_stream_timer: Timer = $Timer

var player : Player
var npc : NPC
var current_dialogue : NpcDialogue

func _ready() -> void:
	pass

func init(_npc : NPC, inc_dialogue : NpcDialogue, p : Player) -> void:
	npc = _npc
	npc_name.text = npc.stats_component.base.name
	player = p
	current_dialogue = inc_dialogue
	self.show()
	start_dialogue()

func start_dialogue() -> void:
	npc_line.text = choose_greeting()
	text_stream_timer.start()
	add_player_lines(current_dialogue.player_lines)

func back_to_start() -> void:
	add_player_lines(current_dialogue.player_lines)

func next_dialogue(dialogue : DialogueLine) -> void:
	npc_line.visible_characters = 0 # resets the text streaming effect
	scroll.scroll_vertical = 0 # scrolls up os npc line visible
	text_stream_timer.start()
	if dialogue.content.contains("{player}"): # adds player name to lines
		var new_line = dialogue.content.format({"player" : player.stats_component.base.name})
		npc_line.text = new_line
	else:
		npc_line.text = dialogue.content
	#if dialogue.id_to_lock != "": # locks dialogue / might not be used bc so rare
	#	lock_dialogue(dialogue.id_to_unlock)
	if dialogue.id_to_unlock != "": # unlocks dialogue
		unlock_dialogue(dialogue.id_to_unlock)
	if dialogue.closes_dialogue: # only shows the exit button
		if dialogue.can_exit:
			for i in button_container.get_children():
				if !i.name == "CloseDialogueButton":
					i.queue_free()
		else:
			# cannot close dialogue
			push_error("both closes_dialogue and !can_exit = true (dialoguebox)")
	else:
		add_player_lines(dialogue.player_lines)

func choose_greeting() -> String:
	var available_greetings : Array[Greeting]
	for i in current_dialogue.greetings:
		if i:
			if !i.is_locked:
				var can_be_added = true
				if i is SkillCheckGreeting:
					if player.stats_component.skill_check(i.skill_check) == false:
						can_be_added = false
				elif i is ItemCheckGreeting:
					if player.stats_component.skill_check(i.item_check) == false:
						can_be_added = false
				if can_be_added:
					available_greetings.append(i)
	var picked_line : Greeting = available_greetings.pick_random()
	var random_line : String
	if picked_line: # 
		random_line = picked_line.content
	else:
		random_line = "i have no greeting"
	#var random_line : String = current_dialogue.greetings.pick_random()
	if random_line.contains("{player}"): # adds player name to dialogue
		var new_line = random_line.format({"player" : player.stats_component.base.name})
		return new_line
	return random_line

func add_player_lines(player_lines : Array[PlayerLine]) -> void:
	for i in button_container.get_children():
		if !i.name == "CloseDialogueButton":
			i.queue_free()
	for i in player_lines:
		if i:
			if !i.is_locked:
				var can_proceed = true
				if i is SkillCheckPlayerLine:
					if player.stats_component.skill_check(i.skill_check) == false:
						can_proceed = false
				elif i is ItemCheckPlayerLine:
					if player.stats_component.skill_check(i.item_check) == false:
						can_proceed = false
				if can_proceed:
					var new_button = Button.new()
					new_button.text = i.content
					if i.already_said:
						new_button.add_theme_color_override("font_color", "DARK_SLATE_GRAY")
					new_button.pressed.connect(self._dialogue_button_pressed.bind(i))
					button_container.add_child(new_button)
		else:
			push_error("player missing lines (dialoguebox)")
	if player_lines.size() == 0:
		var new_button = Button.new()
		new_button.pressed.connect(self._dialogue_button_pressed.bind(PlayerLine.new()))
		new_button.text = "(Continue)"
		button_container.add_child(new_button)
	button_container.remove_child(close_dialogue_button)
	button_container.add_child(close_dialogue_button) # a bit dumb, but makes sure this is at the bottom

func _dialogue_button_pressed(chosen_line : PlayerLine): # when any player dialogue pressed
	chosen_line.already_said = true
	if chosen_line.npc_line:
		var line = chosen_line.npc_line
		if line is DialogueLineAction:
			if line.action == Enums.DialogueAction.FOLLOW:
				lock_dialogue("follow")
				unlock_dialogue("unfollow")
				npc.follow(player)
			elif line.action == Enums.DialogueAction.UNFOLLOW:
				lock_dialogue("unfollow")
				unlock_dialogue("follow")
				npc.unfollow()
			elif line.action == Enums.DialogueAction.SHOP:
				player.gui.init_shop(player, npc)		# which is better??
				#get_parent().init_shop(player, npc)	# which is better??
			elif line.action == Enums.DialogueAction.TRADE:
				print("trade")
			elif line.action == Enums.DialogueAction.COMBAT:
				print("combat")
			#TODO - handle dialoguebox after/before action
			next_dialogue(chosen_line.npc_line)
		elif chosen_line is PlayerLineSkillCheck:
			if player.stats_component.skill_check(chosen_line.skill_check) == true:
				next_dialogue(chosen_line.npc_line)
			else:
				next_dialogue(chosen_line.on_fail_line)
		elif chosen_line is PlayerLineItemCheck:
			var new_slotdata = SlotData.new()
			new_slotdata.item_data = chosen_line.item_check.item
			new_slotdata.quantity = chosen_line.item_check.amount
			if player.gui.main_gui.item_check(new_slotdata) == true:
				next_dialogue(chosen_line.npc_line)
			else:
				next_dialogue(chosen_line.on_fail_line)
		else:
			next_dialogue(chosen_line.npc_line)
	else:
		print("dialogue has no next dialogue or anything else to end dialogue (dialogue box)")
		back_to_start()

func lock_dialogue(id : String) -> void:
	for i in current_dialogue.player_lines:
		if !i.is_locked:
			if i.id == id:
				i.is_locked = true

func unlock_dialogue(id : String) -> void:
	for i in current_dialogue.player_lines:
		if i.is_locked:
			if i.id == id:
				i.is_locked = false

func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			npc_line.visible_ratio = 1
			# "Skips" the text streaming effect

func _on_text_box_toggle_pressed() -> void:
	if text_box_toggle.button_pressed:
		text_box.visible = false
	else:
		text_box.visible = true

func _on_timer_timeout() -> void:
	if npc_line.visible_ratio < 1:
		npc_line.visible_characters += 1
	else:
		text_stream_timer.stop()

func _on_close_dialogue_button_pressed() -> void:
	text_stream_timer.stop()
	npc_line.visible_characters = 0 # resets the text streaming effect
	self.hide()
	npc = null
	player.gui.close_gui()
	player = null
