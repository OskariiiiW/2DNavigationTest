extends Resource

class_name ElementDmg

@export var element : Enums.Element
@export var value : int
@export var penetration : int

func init(e : Enums.Element, v : int, p : int) -> void: # do NOT change to _init() - gives 7 untraceable errors
	element = e
	value = v
	penetration = p
