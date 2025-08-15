extends CanvasLayer

class_name GUI

signal mouse_clicked(button)

enum GUIState {NONE, INVENTORY, DIALOGUE, SHOP}

@onready var main_gui: MainGUI = $MainGUI
@onready var dialogue_box: Control = $DialogueBox
@onready var shop_ui: Control = $ShopUI
@onready var notifications: Control = $Notifications
@onready var pause_menu: PauseMenu = $PauseMenu
@onready var timer: Timer = $Timer				# atm works as a regen tick, maybe move to level?

var player : Player
var gui_state : GUIState

func _ready() -> void:
	var player_call = get_tree().get_nodes_in_group("Player") # or would get_parent be better??
	player = player_call[0]
	main_gui.player_inv = player.inv
	main_gui.reset_player_inventory()
	timer.start()

func init_dialogue(n : NPC, d : NpcDialogue) -> void:
	player.set_state(Enums.State.DIALOGUE)
	dialogue_box.init(n, d, player)
	gui_state = GUIState.DIALOGUE

func init_shop(p : Player, n : NPC) -> void:
	dialogue_box._on_close_dialogue_button_pressed() # closes dialogue
	shop_ui.init(p, n)
	gui_state = GUIState.SHOP
	# set state is in shop_ui bc also checks if npc inv

func add_message(con : String, typ : int, col : String) -> void: #content, type, color
	notifications.message_box.add_message(con, typ, col, false) #dont_add is bc internal in messagebox
	# type - 0 = all, 1 = dialogue, 2 = combat, 3 = misc, 4 = system

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		if !pause_menu.visible:
			pause_menu.pause()
		else:
			pause_menu.resume()

	if Input.is_action_just_pressed("inventory"):
		if gui_state == GUIState.NONE:
			main_gui.show()
			player.set_state(Enums.State.DIALOGUE)
			gui_state = GUIState.INVENTORY
		elif gui_state == GUIState.INVENTORY:
			main_gui.close_inventory()
			close_gui()

func set_gui_state(state : int) -> void:
	if state == 0:
		gui_state = GUIState.NONE
	elif state == 1:
		gui_state = GUIState.INVENTORY
	elif state == 2:
		gui_state = GUIState.DIALOGUE
	elif state == 3:
		gui_state = GUIState.SHOP

func close_gui() -> void: # does not actually close anything, just sets state and enables player controls
	gui_state = GUIState.NONE
	player.set_state(Enums.State.IDLE)

func _on_timer_timeout() -> void:
	var node_group = get_tree().get_nodes_in_group("Regeneratable")
	for i in node_group:
		i.stats_component.regeneration_tick()

func _on_mouse_click_area_gui_input(_event: InputEvent) -> void:
	if Input.is_action_just_pressed("left_click"):
		mouse_clicked.emit(1)
	#elif Input.is_action_just_pressed("right_click"): # atm doesnt exist
	elif Input.is_action_just_pressed("scroll_up"):
		mouse_clicked.emit(3)
	elif Input.is_action_just_pressed("scroll_down"):
		mouse_clicked.emit(4)
