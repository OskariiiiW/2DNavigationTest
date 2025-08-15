extends Resource

class_name ItemData

# might need texture variable at least in weapons, unless icon is going to do it instead

@export var name : String
@export var type : Enums.SlotType
@export var description : String
@export var value : int
@export var is_stackable : bool
@export var tier : Enums.Tier
@export var icon : Texture2D
