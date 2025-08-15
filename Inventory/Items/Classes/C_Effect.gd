extends Resource

class_name Effect

@export var buff_type : Enums.BuffType
@export var element : Enums.Element
@export var effect_type : Enums.EffectType # restore, enhance...
@export var stat_type : Enums.StatType #hp, sp, mp, def, atk...
@export var amount_type : Enums.AmountType #flat and %
@export var value : float
@export var duration : float
@export var can_stack : bool
@export var icon : Texture2D
