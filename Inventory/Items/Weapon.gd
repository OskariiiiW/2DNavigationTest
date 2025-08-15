extends Node2D

class_name Weapon

@export var weapon : WeaponData
@export var weapon_owner : CharacterBody2D

var atk : int
var cdmg : float # crit dmg, crit rate fetched in check_if_crit()
var element_stats : Array[ElementStat] # all offensive stats related to elements
var total_dmg : Array[ElementDmg]

var rng = RandomNumberGenerator.new()

func _ready() -> void:
	if weapon_owner:
		offensive_stats_changed()
	else:
		push_error("weapon owner missing in ", get_parent().get_parent().name)

func offensive_stats_changed() -> void: # TODO - probs needs a signal in stats_comp to update after buffs
	atk = weapon_owner.stats_component.attack
	cdmg = weapon_owner.stats_component.crit_damage
	element_stats = weapon_owner.stats_component.element_stats.duplicate()

func update_dmg_values() -> void:
	total_dmg.clear()
	var crit : float # saves many lines of code
	if check_if_crit():
		crit = 1 + cdmg
	else:
		crit = 1.0
	var divider : int = weapon.damage.size()
	var new_atk : int = roundi(roundf(atk) / divider) # excessive rounding bc of yellow warning
	for i in weapon.damage:
		var new_element_dmg = ElementDmg.new()
		#var new_element_dmg : ElementDmg
		new_element_dmg.element = i.element
		var found_element : bool
		for x in element_stats:
			if i.element == x.element:
				found_element = true
				#var dmg_calc = ((i.value + new_atk) * dmg_modifier) * (1 + x.dmg_bonus)
				#new_element_dmg = ElementDmg.new(i.element, dmg_calc, x.penetration)
				new_element_dmg.value = ((i.value + new_atk) * crit) * (1 + x.dmg_bonus)
				new_element_dmg.penetration = x.penetration
				break
		if !found_element:
			new_element_dmg.value = ((i.value + new_atk) * crit)
			#var dmg_calc = ((i.value + new_atk) * dmg_modifier)
			#new_element_dmg = ElementDmg.new(i.element, dmg_calc, 0)
		total_dmg.append(new_element_dmg)

func attack() -> void:
	print("this is should not be visible (weapon)")

func change_weapon(new_weapon : WeaponData) -> void:
	weapon = new_weapon
	offensive_stats_changed()

func check_if_crit() -> bool:
	var is_crit = rng.randf_range(0.0, 100.0)
	var crate = weapon_owner.stats_component.crit_rate
	if is_crit <= crate:
		print("Crit!!! (weapon)")
		return true
	return false
