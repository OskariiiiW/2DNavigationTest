extends ItemData

class_name WeaponData

@export var damage : Array[ElementDmg]
@export var knockback : float
@export var w_type :  Enums.WeaponType # to know which scene to use
@export var effects : Array[Effect] # effects the weapon has that will be handled as buffs
@export var on_hit_effects : Array[Effect] # effects the weapon will apply after hit
