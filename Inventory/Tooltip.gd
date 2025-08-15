extends Control

@onready var l_name: Label = $Margin/VBox/Name
@onready var l_desc: Label = $Margin/VBox/Desc
@onready var stat_container: VBoxContainer = $Margin/VBox/StatContainer
@onready var l_value: Label = $Margin/VBox/Value

var data : ItemData

var mouse_did_enter : bool

func _ready() -> void:
	l_name.text = data.name
	l_name.label_settings.set_font_color(get_rarity_color())
	l_desc.text = data.description
	# check if has stats, if does, show statcontainer - also instantiate statnodes
	l_value.text = str(data.value)

func init(item_data : ItemData) -> void:
	data = item_data

func get_rarity_color():
	if data:
		if data.tier == 0: #common
			return "Gray"
		elif data.tier == 1: #uncommon
			return "Light_green"
		elif data.tier == 2: #rare
			return "Powder_blue"
		elif data.tier == 3: #epic
			return "Violet"
		elif data.tier == 4: #legendary
			return "Gold"
		elif data.tier == 5: #mythic
			return "Purple"
		elif data.tier == 6: #godly
			return "Deep_sky_blue"
		elif data.tier == 7: #demonic
			return "Crimson"
