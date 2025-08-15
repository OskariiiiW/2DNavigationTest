extends Control

@onready var buff_container: VBoxContainer = $Buffs/Margin/BuffContainer
@onready var hp_bar: ProgressBar = $StatBars/Margin/VBox/HpBar
@onready var hp_label: Label = $StatBars/Margin/VBox/HpBar/HpLabel
@onready var sp_bar: ProgressBar = $StatBars/Margin/VBox/SpBar
@onready var sp_label: Label = $StatBars/Margin/VBox/SpBar/SpLabel
@onready var mp_bar: ProgressBar = $StatBars/Margin/VBox/MpBar
@onready var mp_label: Label = $StatBars/Margin/VBox/MpBar/MpLabel
@onready var message_box: Control = $MessageBox

func update_hp_bar(hp : int, hp_max : int) -> void:
	hp_bar.max_value = hp_max
	hp_bar.value = hp
	hp_label.text = str(hp, "/", hp_max)

func update_sp_bar(sp : int, sp_max : int) -> void:
	sp_bar.max_value = sp_max
	sp_bar.value = sp
	sp_label.text = str(sp, "/", sp_max)

func update_mp_bar(mp: int, mp_max : int) -> void:
	mp_bar.max_value = mp_max
	mp_bar.value = mp
	mp_label.text = str(mp, "/", mp_max)

func add_buff(effect : Effect) -> void:
	var buff_node : Buff = preload("res://GUI/Buffs/Buff.tscn").instantiate()
	buff_node.init(effect)
	buff_node.buff_effect_sent.connect(on_buff_effect_received)
	buff_container.add_child(buff_node)

func on_buff_effect_received(effect : Effect, buff_state : int) -> void:
	get_parent().player.stats_component.handle_buff(effect, buff_state)

#func add_message22(content : String) -> void: # does anything use this?
#	message_box.add_message(content, 1, "Black")
