extends ItemData

class_name EquipmentData

#{NONE, PHYSICAL, POISON, MAGICAL, FIRE, ICE, AIR, EARTH, HOLY, CURSE}

@export var physical : int # defence values - res should be effect instead??
@export var poison : int
@export var magical : int
@export var fire : int
@export var ice : int
@export var air : int
@export var earth : int
@export var holy : int
@export var curse : int
@export var effects : Array[Effect]
