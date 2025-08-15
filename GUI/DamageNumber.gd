extends Control

class_name DamageNumber

@onready var label: Label = $Label
@onready var timer: Timer = $Timer

var value : String
var element : Enums.Element

func _ready() -> void:
	label.text = value
	label.label_settings.font_color = get_element_color()
	timer.start()

func get_element_color() -> String:
	if element == Enums.Element.NONE:
		push_error("Attack missing element (dmg number)")
	elif element == Enums.Element.PHYSICAL:
		return "Gray"
	elif element == Enums.Element.POISON:
		return "Green"
	elif element == Enums.Element.MAGICAL:
		return "Blue"
	elif element == Enums.Element.FIRE:
		return "Red"
	elif element == Enums.Element.ICE:
		return "Light_blue"
	elif element == Enums.Element.AIR:
		return "Azure"
	elif element == Enums.Element.EARTH:
		return "Brown"
	elif element == Enums.Element.HOLY:
		return "Gold"
	elif element == Enums.Element.CURSE:
		return "Gold"
	return "White"
	

func init(d : String, e : Enums.Element) -> void:
	value = d
	element = e

func _on_timer_timeout() -> void:
	queue_free()
