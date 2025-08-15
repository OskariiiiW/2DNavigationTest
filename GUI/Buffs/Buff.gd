extends TextureRect

class_name Buff

signal buff_effect_sent(effect, buff_state)

@onready var label: Label = $Label
@onready var timer: Timer = $Timer

var effect : Effect
var time_left : float

func _ready() -> void:
	if effect:
		time_left = effect.duration
		handle_time_label()
		if effect.icon:
			texture = effect.icon
	else:
		print("there is a buff with no effect (buff)")
	timer.start()

func init(data : Effect):
	effect = data

func handle_time_label():
	if time_left > 60:
			if time_left / 60 > 60:
				var hours = roundf(time_left / 360)
				label.text = str(hours) + "h"
			else:
				var minutes = time_left / 60
				label.text = str(minutes) + "m"
	else:
		label.text = str(int(time_left), "s")

func _on_timer_timeout(): # 1 sec = 1.0
	time_left -= timer.wait_time
	if time_left == 0:
		buff_effect_sent.emit(effect, 2) # 0 = ADD, 1 = TICK, 2 = REMOVE
	elif time_left < 0: # buff icon will stay for an extra second
		queue_free()
	else:
		if effect.effect_type == Enums.EffectType.RESTORE or effect.effect_type == Enums.EffectType.DAMAGE: 
		# dunno if any other stat should do ticks
			buff_effect_sent.emit(effect, 1)
	handle_time_label()
