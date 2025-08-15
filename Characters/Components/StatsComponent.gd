extends Damageable

class_name StatsComponent

enum BuffState {ADD, TICK, REMOVE, GEARADD, GEARREMOVE}

@export var base : BaseStats

var health_regen : int = 1
var stamina : int = 1	# SP
var stamina_max : int = 1
var stamina_regen : int = 1
var magicka : int = 1	# MP
var magicka_max : int = 1
var magicka_regen : int = 1
var attack : int = 0
var crit_rate : float = 0
var crit_damage : float = 0.5

var is_defeated : bool
@export var buffs : Array[Effect]
@export var gear_buffs : Array[Effect] # buffs/debuffs gained from gear

#func init_element_stats() -> void:
#	if base.element_stats.size() == 0:
#		for i in Enums.Element.values():
#			if i != Enums.Element.NONE:
#				var new_element = ElementStat.new()
#				new_element.element = i
#				base.element_stats.append(new_element)
#	elif base.element_stats.size() != Enums.Element.values().size() - 1: # [0] is NONE
		#var missing_elements = {"phys" : false, "pois" : false, "mag" : false, "fire" : false, 
		#"ice" : false, "air" : false, "earth" : false, "holy" : false, "curse" : false}
#		var elements = {1 : false, 2 : false, 3 : false, 4 : false \
#		, 5 : false, 6 : false, 7 : false, 8 : false, 9 : false}
#		for i in base.element_stats:
#			elements[i.element] = true
#		for element in elements:
#			if elements[element] == false:
#				var new_element = ElementStat.new()
#				new_element.element = element
#				base.element_stats.append(new_element)
#	element_stats = base.element_stats.duplicate()

func _ready() -> void: #TODO - include potential buffs - wtf u mean??
	if get_parent() is Player:
		is_player = true
	elif get_parent() is NPC:
		pass
	else:
		print("parent is weird (statscomponent) ", get_parent().name)
	if base:
		health_max = base.hp
		stamina_max = base.sp
		magicka_max = base.mp
		attack = base.attack
		crit_rate = base.crit_rate
		crit_damage = base.crit_damage
		health = health_max
		stamina = stamina_max
		magicka = magicka_max
		health_regen = base.hp_regen
		stamina_regen = base.sp_regen
		magicka_regen = base.mp_regen
		element_stats = base.element_stats
		#init_element_stats()

		await get_tree().create_timer(1.0).timeout 	# to give time for every _ready() call
													#TODO - replace above with something better
		load_buffs()
	elif get_parent() is Player:
		push_error("base stats missing on player (statscomponent)")

func skill_check(check : DialogueSkillCheck) -> bool:
	if check.skill == Enums.StatType.HP:
		if health >= check.required:
			return true
	return false

func regeneration_tick() -> void:
	if !is_defeated:
		if (health != health_max or health_regen < 0) and health_max > 0:
			health += health_regen
			#if health > health_max:
			#	print("hp was over max (statscomponent)")
			#	health = health_max
			if health <= 0: #elif
				print("death by negative regen (stats component)")
				health = 0
				handle_defeat()
			if is_player:
				notifications_node.update_hp_bar(health, health_max)
		if (stamina != stamina_max or stamina_regen < 0) and stamina_max > 0:
			stamina += stamina_regen
			#if stamina > stamina_max:
			#	print("sp was over max (statscomponent)")
			#	stamina = stamina_max
			if stamina < 0: #elif
				stamina = 0
			if get_parent() is Player:
				notifications_node.update_sp_bar(stamina, stamina_max)
		if (magicka != magicka_max or magicka_regen < 0) and magicka_max > 0:
			magicka += magicka_regen
			#if magicka > magicka_max:
			#	print("mp was over max (statscomponent)")
			#	magicka = magicka_max
			if magicka < 0: #elif
				magicka = 0
			if get_parent() is Player:
				notifications_node.update_mp_bar(magicka, magicka_max)

func handle_defeat() -> void:
	print("deeeeaddd (statscomponent)")
	is_defeated = true
	if is_player:
		get_parent().set_state(Enums.State.DEFEATED)

func load_buffs() -> void: # loads existing buffs
	var new_buffs : Array[Effect] = buffs.duplicate()
	buffs.clear()
	var new_gear_buffs : Array[Effect] = gear_buffs.duplicate()
	gear_buffs.clear()
	if is_player:
		notifications_node = get_parent().gui.notifications
		notifications_node.update_hp_bar(health, health_max)
		notifications_node.update_sp_bar(stamina, stamina_max)
		notifications_node.update_mp_bar(magicka, magicka_max)
		for i in new_buffs:
			if i.duration != 0:
				notifications_node.add_buff(i)
			handle_buff(i, BuffState.ADD) #true)
	else: # NPC
		for i in new_buffs:
			if i.duration != 0:
				add_npc_buff(i)
			else:
				handle_buff(i, BuffState.ADD) #true)
	for i in new_gear_buffs:
		handle_buff(i, BuffState.ADD) #true)

func create_element_stat(ele : Enums.Element, pen : int, dmg : int, def : int, res : int) -> void:
	var new_e_stat = ElementStat.new()
	new_e_stat.element = ele
	if pen > 0:
		new_e_stat.penetration = pen
	if dmg > 0:
		new_e_stat.dmg_bonus = dmg
	if def > 0:
		new_e_stat.defence = def
	if res > 0:
		new_e_stat.resistance = res
	print("new element stat created (stats component)")
	element_stats.append(new_e_stat)

func add_npc_buff(effect : Effect) -> void:
	var buff_node : Buff = preload("res://GUI/Buffs/NpcBuff.tscn").instantiate()
	buff_node.init(effect)
	buff_node.buff_effect_sent.connect(on_buff_effect_received)
	add_child(buff_node)
	buffs.append(effect)

func remove_debuff() -> void: # removes the first debuff
	for i in buffs.size():
		if buffs[i]:
			if buffs[i].buff_type == Enums.BuffType.DEBUFF:
				buffs.pop_at(i)
				break
		else:
			print("buffs[i] doesnt exist (statscomponent)")

func handle_buff(effect : Effect, state : BuffState) -> void: #(effect : Effect, is_added : bool) -> void:
	var modifier : int = 1 # so add and remove can use same code
	var new_value # shortens code if same calc value used 2x
	if state == BuffState.ADD: #is_added:
		var duplicate_found : bool
		for i in buffs:
			if i == effect:
				if effect.can_stack: # checks if duplicate buff exists
					print("buff added, is_player: ", is_player)
					buffs.append(effect)
					duplicate_found = true
					break
		if !duplicate_found:
			print("buff added, is_player: ", is_player)
			buffs.append(effect)
	elif state == BuffState.REMOVE:
		for i in buffs.size(): # removes buff from buffs array
			if buffs[i] == effect:
				buffs.pop_at(i)
				print("buff removed from array")
				break
	elif state == BuffState.GEARADD: #
		gear_buffs.append(effect)
	elif state == BuffState.GEARREMOVE: #
		for i in gear_buffs.size(): # removes buff from gear buffs array
			if gear_buffs[i] == effect:
				gear_buffs.pop_at(i)
				print("buff removed from gear array")
				break
	if effect.buff_type == Enums.BuffType.DEBUFF or effect.buff_type == Enums.BuffType.CURSE:
		if state == BuffState.ADD or state == BuffState.TICK or state == BuffState.GEARADD:
			modifier = -1 # below debug only
		if effect.effect_type == Enums.EffectType.RESTORE or effect.effect_type == Enums.EffectType.ENHANCE \
		or effect.effect_type == Enums.EffectType.REGEN:
			push_error("(statscomponent) Buff with incorrect bufftype on ", base.name)
	elif effect.buff_type == Enums.BuffType.BUFF:
		if state == BuffState.REMOVE or state == BuffState.GEARREMOVE:
			modifier = -1 # below debug only
		if effect.effect_type == Enums.EffectType.DAMAGE or effect.effect_type == Enums.EffectType.WEAKEN \
		or effect.effect_type == Enums.EffectType.REGENDOWN:
			push_error("(statscomponent) Debuff with incorrect bufftype on ", base.name)
	#if state != BuffState.ADD and !is_defeated: # tick dmg or restore
	if state == BuffState.TICK and !is_defeated: # tick dmg or restore
		if effect.effect_type == Enums.EffectType.RESTORE or effect.effect_type == Enums.EffectType.DAMAGE:
			if effect.stat_type == Enums.StatType.HP: # above - only for hp,sp or mp non max/regen values
				if effect.effect_type == Enums.EffectType.RESTORE:
					if effect.amount_type == Enums.AmountType.FLAT:
						health += roundi(effect.value)
					else:
						health += roundi(effect.value / 100.0) * health_max
					if health > health_max:
						health = health_max
				elif effect.effect_type == Enums.EffectType.DAMAGE:
					var new_dmg = ElementDmg.new()
					if effect.amount_type == Enums.AmountType.FLAT:
						new_dmg.init(effect.element, roundi(effect.value), 99999) # last is pen
					else:
						new_value = (effect.value / 100) * health_max
						new_dmg.init(effect.element, roundi(new_value), 99999) 
					damage(new_dmg)
			elif effect.stat_type == Enums.StatType.SP:
				if effect.amount_type == Enums.AmountType.FLAT:
					stamina += roundi(effect.value * modifier)
				else:
					stamina += roundi(effect.value / 100.0) * stamina_max * modifier
				print(stamina)
				if stamina > stamina_max:
					stamina = stamina_max
			elif effect.stat_type == Enums.StatType.MP:
				if effect.amount_type == Enums.AmountType.FLAT:
					magicka += roundi(effect.value * modifier)
				else:
					magicka += roundi(effect.value / 100.0) * magicka_max * modifier
				if magicka > magicka_max:
					magicka = magicka_max
			else:
				push_error("stat type with other than hp/sp/mp with restore or damage (statscomponent)")
			return
	elif is_defeated:
		print("cannot be damaged/restored while defeated (statscomponent)")
		return
	if effect.stat_type == Enums.StatType.HP:					# HP
		if effect.effect_type == Enums.EffectType.ENHANCE or effect.effect_type == Enums.EffectType.WEAKEN:
			if effect.amount_type == Enums.AmountType.FLAT:
				health_max += roundi(effect.value) * modifier
				health += roundi(effect.value)
			else:
				new_value = effect.value / 100.0 * base.hp
				health_max += new_value * modifier
				health += new_value
			if health > health_max:
				health = health_max
			if is_player:
				if health_max < 1:
					health = 1
					notifications_node.update_hp_bar(health, 1)
				else:
					notifications_node.update_hp_bar(health, health_max)
		elif effect.effect_type == Enums.EffectType.REGEN or effect.effect_type == Enums.EffectType.REGENDOWN:
			if effect.amount_type == Enums.AmountType.FLAT:
				health_regen += roundi(effect.value) * modifier
			else:
				health_regen += ((roundi(effect.value / 100.0)) * base.hp_regen) * modifier
				# no defeat check bc its gonna happen in regen()
	elif effect.stat_type == Enums.StatType.SP:					# SP
		if effect.effect_type == Enums.EffectType.ENHANCE or effect.effect_type == Enums.EffectType.WEAKEN:
			if effect.amount_type == Enums.AmountType.FLAT:
				stamina_max += roundi(effect.value) * modifier
				if modifier == 1: # makes character not lose current sp/mp when buff ends
					stamina += roundi(effect.value)
			else:
				new_value = effect.value / 100.0 * base.sp
				stamina_max += new_value * modifier
				if modifier == 1: # makes character not lose current sp/mp when buff ends
					stamina += new_value
			if stamina > stamina_max:
				stamina = stamina_max
			if is_player:
				if stamina_max < 0:
					stamina = 0
					notifications_node.update_sp_bar(stamina, 0)
				else:
					notifications_node.update_sp_bar(stamina, stamina_max)
		elif effect.effect_type == Enums.EffectType.REGEN or effect.effect_type == Enums.EffectType.REGENDOWN:
			if effect.amount_type == Enums.AmountType.FLAT:
				stamina_regen += roundi(effect.value) * modifier
			else:
				stamina_regen += ((roundi(effect.value / 100.0)) * base.sp_regen) * modifier
	elif effect.stat_type == Enums.StatType.MP:					# MP
		if effect.effect_type == Enums.EffectType.ENHANCE or effect.effect_type == Enums.EffectType.WEAKEN:
			if effect.amount_type == Enums.AmountType.FLAT:
				magicka_max += roundi(effect.value) * modifier
				if modifier == 1:
					magicka += roundi(effect.value)
			else:
				new_value = effect.value / 100.0 * base.mp
				magicka_max += new_value * modifier
				if modifier == 1:
					magicka += new_value
			if magicka > magicka_max:
				magicka = magicka_max
			if is_player:
				if magicka_max < 0:
					magicka = 0
					notifications_node.update_mp_bar(magicka, 0)
				else:
					notifications_node.update_mp_bar(magicka, magicka_max)
		elif effect.effect_type == Enums.EffectType.REGEN or effect.effect_type == Enums.EffectType.REGENDOWN:
			if effect.amount_type == Enums.AmountType.FLAT:
				magicka_regen += roundi(effect.value) * modifier
			else:
				magicka_regen += ((roundi(effect.value / 100.0)) * base.mp_regen) * modifier
	elif effect.stat_type == Enums.StatType.ATK:				# ATK
		if effect.effect_type == Enums.EffectType.ENHANCE or effect.effect_type == Enums.EffectType.WEAKEN:
			if effect.amount_type == Enums.AmountType.FLAT:
				attack += roundi(effect.value) * modifier
			else:
				attack += ((roundi(effect.value / 100.0)) * base.attack) * modifier
		else:
			push_error("atk restore/regen not implemented (stats component)")
	elif effect.stat_type == Enums.StatType.CRATE:				# CRATE
		if effect.effect_type == Enums.EffectType.ENHANCE or effect.effect_type == Enums.EffectType.WEAKEN:
			if effect.amount_type == Enums.AmountType.PERCENT:
				crit_rate += effect.value * modifier
			else:
				push_error("crit rate buff only % (stats component)")
		else:
			push_error("crate restore/regen not implemented (stats component)")
	elif effect.stat_type == Enums.StatType.CDMG:				# CDMG
		if effect.effect_type == Enums.EffectType.ENHANCE or effect.effect_type == Enums.EffectType.WEAKEN:
			if effect.amount_type == Enums.AmountType.PERCENT:
				crit_damage += effect.value * modifier
			else:
				push_error("crit dmg buff only % (stats component)")
		else:
			push_error("cdmg restore/regen not implemented (stats component)")
	elif effect.stat_type == Enums.StatType.EPEN:				# EPEN
		if effect.effect_type == Enums.EffectType.ENHANCE or effect.effect_type == Enums.EffectType.WEAKEN:
			var found_element : bool # used to create new element_stat if doesnt exist for element
			var final_value = roundi(effect.value) * modifier
			if effect.amount_type == Enums.AmountType.FLAT:
				for i in element_stats:
					if effect.element == i.element:
						i.penetration += roundi(effect.value) * modifier
						found_element = true
						break
				if !found_element:
					create_element_stat(effect.element, final_value, 0, 0, 0)
			else:
				push_error("epen % not implemented (stats component)") # probs never will bc res kinda does same
		else:
			push_error("epen restore/regen not implemented (stats component)")
	elif effect.stat_type == Enums.StatType.EDMG:				# EDMG
		if effect.effect_type == Enums.EffectType.ENHANCE or effect.effect_type == Enums.EffectType.WEAKEN:
			var found_element : bool # used to create new element_stat if doesnt exist for element
			var final_value = roundi(effect.value) * modifier
			if effect.amount_type == Enums.AmountType.PERCENT:
				for i in element_stats:
					if effect.element == i.element:
						i.dmg_bonus += roundi(effect.value) * modifier
						found_element = true
						break
				if !found_element:
					create_element_stat(effect.element, 0, final_value, 0, 0)
			else:
				push_error("edmg flat not implemented (stats component)")
		else:
			push_error("edmg restore/regen not implemented (stats component)")
	elif effect.stat_type == Enums.StatType.DEF:				# DEF
		if effect.effect_type == Enums.EffectType.ENHANCE or effect.effect_type == Enums.EffectType.WEAKEN:
			var found_element : bool # used to create new element_stat if doesnt exist for element
			var final_value = roundi(effect.value) * modifier
			if effect.amount_type == Enums.AmountType.FLAT:
				for i in element_stats:
					if effect.element == i.element:
						i.defence += roundi(effect.value) * modifier
						found_element = true
						break
				if !found_element:
					create_element_stat(effect.element, 0, 0, final_value, 0)
			else:
				push_error("element def % not implemented (stats component)") # never will bc res kinda same
		else:
			push_error("def restore/regen not implemented (stats component)")
	elif effect.stat_type == Enums.StatType.RES:				# RES
		if effect.effect_type == Enums.EffectType.ENHANCE or effect.effect_type == Enums.EffectType.WEAKEN:
			var found_element : bool # used to create new element_stat if doesnt exist for element
			var final_value = roundi(effect.value) * modifier
			if effect.amount_type == Enums.AmountType.PERCENT:
				for i in element_stats:
					if effect.element == i.element:
						i.resistance += roundi(effect.value) * modifier
						found_element = true
						break
				if !found_element:
					create_element_stat(effect.element, 0, 0, 0, final_value)
			else:
				push_error("element res flat not implemented (stats component)") # never will bc def kinda same
		else:
			push_error("res restore/regen not implemented (stats component)")
	#elif effect.stat_type == Enums.StatType.SPEED:				# SPEED

#PHYSICAL, POISON, MAGICAL, FIRE, ICE, AIR, EARTH, HOLY, CURSE}
func handle_gear_stats(phy : int, poi : int, mag : int, fir : int, ice : int\
, air : int, ear : int, hol : int, cur : int, is_added : bool) -> void:
	var modifier : int = 1
	print("handle gear stats (stats component)")
	if !is_added:
		modifier = -1
	if phy != 0:
		var found_element : bool
		for i in element_stats:
			if i.element == Enums.Element.PHYSICAL:
				i.defence += phy * modifier
				found_element = true
				break
		if !found_element:
			create_element_stat(Enums.Element.PHYSICAL, 0, 0, phy, 0)
	if poi != 0:
		var found_element : bool
		for i in element_stats:
			if i.element == Enums.Element.POISON:
				i.defence += poi * modifier
				found_element = true
				break
		if !found_element:
			create_element_stat(Enums.Element.POISON, 0, 0, poi, 0)
	if mag != 0:
		var found_element : bool
		for i in element_stats:
			if i.element == Enums.Element.MAGICAL:
				i.defence += mag * modifier
				found_element = true
				break
		if !found_element:
			create_element_stat(Enums.Element.MAGICAL, 0, 0, mag, 0)
	if fir != 0:
		var found_element : bool
		for i in element_stats:
			if i.element == Enums.Element.FIRE:
				i.defence += fir * modifier
				found_element = true
				break
		if !found_element:
			create_element_stat(Enums.Element.FIRE, 0, 0, fir, 0)
	if ice != 0:
		var found_element : bool
		for i in element_stats:
			if i.element == Enums.Element.ICE:
				i.defence += ice * modifier
				found_element = true
				break
		if !found_element:
			create_element_stat(Enums.Element.ICE, 0, 0, ice, 0)
	if air != 0:
		var found_element : bool
		for i in element_stats:
			if i.element == Enums.Element.AIR:
				i.defence += air * modifier
				found_element = true
				break
		if !found_element:
			create_element_stat(Enums.Element.AIR, 0, 0, air, 0)
	if ear != 0:
		var found_element : bool
		for i in element_stats:
			if i.element == Enums.Element.EARTH:
				i.defence += ear * modifier
				found_element = true
				break
		if !found_element:
			create_element_stat(Enums.Element.EARTH, 0, 0, ear, 0)
	if hol != 0:
		var found_element : bool
		for i in element_stats:
			if i.element == Enums.Element.HOLY:
				i.defence += hol * modifier
				found_element = true
				break
		if !found_element:
			create_element_stat(Enums.Element.HOLY, 0, 0, hol, 0)
	if cur != 0:
		var found_element : bool
		for i in element_stats:
			if i.element == Enums.Element.CURSE:
				i.defence += cur * modifier
				found_element = true
				break
		if !found_element:
			create_element_stat(Enums.Element.CURSE, 0, 0, cur, 0)

func on_buff_effect_received(effect : Effect, buff_ended : bool) -> void: # npc only
	if buff_ended:
		handle_buff(effect, BuffState.REMOVE)
	else:
		handle_buff(effect, BuffState.ADD)
