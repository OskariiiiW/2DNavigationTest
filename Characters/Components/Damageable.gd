extends Node2D

class_name Damageable

signal damage_taken(dmg, element)

var health
var health_max : int = 1
var element_stats : Array[ElementStat]
var is_player
var notifications_node : Node

func _ready() -> void:
	pass

func damage(inc_damage : ElementDmg) -> void:
	var total_dmg : float = 0
	var found_element : bool
	#print("inc_dmg: ",inc_damage.value, " (damageable)")
	if inc_damage.element != Enums.Element.NONE and element_stats:
		for i in element_stats:
			if inc_damage.element == i.element:
				#print("i.defence: ", i.defence, " inc.pen: ", inc_damage.penetration, \
				#" i.res: ", i.resistance)
				if inc_damage.penetration > 0:
					total_dmg = (inc_damage.value - i.defence / roundf(inc_damage.penetration)) \
					* (1.0 - roundf(i.resistance) / 100)
				else:
					total_dmg = (inc_damage.value - i.defence) * (1 - roundf(i.resistance) / 100)
				found_element = true
				break
	if !found_element: # if does not have resistance or def against element - e stat doesnt exist
		#print("didnt find def/res element (damageable)")
		total_dmg = inc_damage.value # what about element weakness? - then e should exist in e stats
									# so it wouldnt get here
	damage_taken.emit(total_dmg, inc_damage.element)
	if total_dmg > 0:
		health -= roundi(total_dmg)
		if health <= 0:
			health = 0
			handle_defeat()
		if is_player:
			if health_max > 0:
				notifications_node.update_hp_bar(health, health_max)
			elif health_max <= 0:
				notifications_node.update_hp_bar(health, 1)
		
	#print("health: ", health, " total_dmg: ", total_dmg, " (damageable)")

func handle_defeat() -> void:
	pass
