extends Resource

class_name Message

@export var content : String
@export var type : int # 0 = all, 1 = dialogue, 2 = battle, 3 = misc, 4 = system
@export var color : String

func _init(c : String, t : int, clr : String) -> void:
	content = c
	type = t
	if clr:
		color = clr

func init(c : String, t : int, clr : String) -> void:
	content = c
	type = t
	if clr:
		color = clr

#func _ready() -> void:
#	clip_text = true
#	text = content
#	set("theme_override_colors/font_size", 10)
#	if color:
#		set("theme_override_colors/font_color", color)
