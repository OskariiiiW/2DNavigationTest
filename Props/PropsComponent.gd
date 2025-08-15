extends Damageable

class_name PropsComponent

#signal damage_taken(dmg, element)

@export var Name : String
@export var prop_health_max : int # dumb, but necessary
#@export var health_max : int = 1
#@export var element_stats : Array[ElementStat]
@export var loot : SlotData

#var health

func _ready() -> void:
	health_max = prop_health_max
	health = health_max

#func damage(inc_damage : ElementDmg) -> void:
#	var total_dmg : float = 0
#	var found_element : bool
#	if element_stats:
#		for i in element_stats:
#			if inc_damage.element == i.element:
#				total_dmg = (inc_damage.value - (i.defence - inc_damage.penetration)) \
#				* ((roundf(i.resistance)/100 * -1) +1)
#				found_element = true
#				break
#	if !found_element:
#		total_dmg = inc_damage.value + inc_damage.penetration
#	# TODO - send signal to owner to display dmg numbers
#	damage_taken.emit(total_dmg, inc_damage.element)
#	if total_dmg > 0:
#		health -= roundi(total_dmg)
#		if health <= 0:
#			handle_defeat()
#	print(health, " ", total_dmg)
	
func handle_defeat() -> void:
	print("prop defeated, TODO drop loot")
