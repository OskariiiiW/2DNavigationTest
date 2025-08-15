extends Resource

class_name ElementStat

@export var element : Enums.Element
@export var penetration : int 	# penetration that ignores target defence
@export var dmg_bonus : int 	# bonus % dmg for element
@export var defence : int 		# armor value - deduced from inc damage
@export var resistance : int 	# element dmg multiplier

# no elemental penetration bc imo that should be a debuff instead
