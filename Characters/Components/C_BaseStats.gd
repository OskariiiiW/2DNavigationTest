extends Resource

class_name BaseStats # stats that cannot be buffed, and only increased by leveling up

# used for calculating % buffs
@export var name : String
@export var race : Enums.RaceType
@export var hp : int = 1 # max hp
@export var hp_regen : int = 1
@export var sp : int = 1 # max sp
@export var sp_regen : int = 1
@export var mp : int = 1 # max mp
@export var mp_regen : int = 1
@export var attack : int = 1
@export var crit_rate : float = 0
@export var crit_damage : float = 0
@export var element_stats : Array[ElementStat]
