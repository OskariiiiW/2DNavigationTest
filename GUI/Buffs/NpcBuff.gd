extends Timer

class_name NPCBuff

signal buff_effect_sent(effect, buff_ended)

@onready var timer: NPCBuff = $"."

var effect : Effect
var t_time_left : float

func _ready() -> void:
	if effect:
		t_time_left = effect.duration
	else:
		print("there is a buff with no effect (npcbuff)")
	timer.start()

func init(data : Effect):
	effect = data

func _on_timer_timeout(): # 1 sec = 1.0
	t_time_left -= timer.wait_time
	if time_left == 0:
		buff_effect_sent.emit(effect, true)
	elif time_left < 0: # buff icon will stay for an extra second
		queue_free()
	else:
		if effect.effect_type == Enums.EffectType.RESTORE: # dunno if any other stat should do ticks
			buff_effect_sent.emit(effect, false)
