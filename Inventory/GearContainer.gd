extends HBoxContainer

signal GearSlotClicked(slot : ItemSlot, index : int, button : int)

@onready var head_icon: TextureRect = $VBox/Head/HeadIcon
@onready var chest_icon: TextureRect = $VBox/Chest/ChestIcon
@onready var legs_icon: TextureRect = $VBox/Legs/LegsIcon
@onready var feet_icon: TextureRect = $VBox/Feet/FeetIcon
@onready var weapon_icon: TextureRect = $HBox/Weapon/WeaponIcon
@onready var neck_icon: TextureRect = $VBox2/Neck/NeckIcon
@onready var back_icon: TextureRect = $VBox2/Back/BackIcon
@onready var hands_icon: TextureRect = $VBox2/Hands/HandsIcon
@onready var ring_icon: TextureRect = $VBox2/Ring/RingIcon

var head : EquipmentData
var chest : EquipmentData
var legs : EquipmentData
var feet : EquipmentData
var neck : EquipmentData
var back : EquipmentData
var hands : EquipmentData
var ring : EquipmentData
#var weapon : WeaponData

# only function of this script is to not have these in maingui script

#PHYSICAL, POISON, MAGICAL, FIRE, ICE, AIR, EARTH, HOLY, CURSE}
func add_gear_stats(gear : EquipmentData, is_added : bool) -> void:
	var player_call = get_tree().get_nodes_in_group("Player")
	var player = player_call[0]
	player.stats_component.handle_gear_stats(gear.physical, gear.poison, gear.magical, \
	gear.fire, gear.ice, gear.air, gear.earth, gear.holy, gear.curse, is_added)
	var buff_state : int = 0 # add
	if !is_added:
		buff_state = 2 # remove
	for i in gear.effects:
		player.stats_component.handle_buff(i, buff_state)
		# !!!!!buffs are gonna be in the same array as normal buffs

func _on_head_slot_clicked(slot: ItemSlot, index: int, button: int) -> void:
	GearSlotClicked.emit(slot, index, button)
	if slot.slot_data:
		head_icon.hide()
		head = slot.slot_data.item_data
		add_gear_stats(slot.slot_data.item_data, true)
	else:
		head_icon.show()
		add_gear_stats(head, false)
		head = null

func _on_chest_slot_clicked(slot: ItemSlot, index: int, button: int) -> void:
	GearSlotClicked.emit(slot, index, button)
	if slot.slot_data:
		chest_icon.hide()
		chest = slot.slot_data.item_data
		add_gear_stats(slot.slot_data.item_data, true)
	else:
		chest_icon.show()
		add_gear_stats(chest, false)
		chest = null

func _on_legs_slot_clicked(slot: ItemSlot, index: int, button: int) -> void:
	GearSlotClicked.emit(slot, index, button)
	if slot.slot_data:
		legs_icon.hide()
		legs = slot.slot_data.item_data
		add_gear_stats(slot.slot_data.item_data, true)
	else:
		legs_icon.show()
		add_gear_stats(legs, false)
		legs = null

func _on_feet_slot_clicked(slot: ItemSlot, index: int, button: int) -> void:
	GearSlotClicked.emit(slot, index, button)
	if slot.slot_data:
		feet_icon.hide()
		feet = slot.slot_data.item_data
		add_gear_stats(slot.slot_data.item_data, true)
	else:
		feet_icon.show()
		add_gear_stats(feet, false)
		feet = null

func _on_weapon_slot_clicked(slot: ItemSlot, index: int, button: int) -> void:
	GearSlotClicked.emit(slot, index, button)
	if slot.slot_data:
		weapon_icon.hide()
		print("weapon equip handling missing")
	else:
		weapon_icon.show()
		print("weapon remove handling missing")

func _on_neck_slot_clicked(slot: ItemSlot, index: int, button: int) -> void:
	GearSlotClicked.emit(slot, index, button)
	if slot.slot_data:
		neck_icon.hide()
		neck = slot.slot_data.item_data
		add_gear_stats(slot.slot_data.item_data, true)
	else:
		neck_icon.show()
		add_gear_stats(neck, false)
		neck = null

func _on_back_slot_clicked(slot: ItemSlot, index: int, button: int) -> void:
	GearSlotClicked.emit(slot, index, button)
	if slot.slot_data:
		back_icon.hide()
		back = slot.slot_data.item_data
		add_gear_stats(slot.slot_data.item_data, true)
	else:
		back_icon.show()
		add_gear_stats(back, false)
		back = null

func _on_hands_slot_clicked(slot: ItemSlot, index: int, button: int) -> void:
	GearSlotClicked.emit(slot, index, button)
	if slot.slot_data:
		hands_icon.hide()
		hands = slot.slot_data.item_data
		add_gear_stats(slot.slot_data.item_data, true)
	else:
		hands_icon.show()
		add_gear_stats(hands, false)
		hands = null

func _on_ring_slot_clicked(slot: ItemSlot, index: int, button: int) -> void:
	GearSlotClicked.emit(slot, index, button)
	if slot.slot_data:
		ring_icon.hide()
		ring = slot.slot_data.item_data
		add_gear_stats(slot.slot_data.item_data, true)
	else:
		ring_icon.show()
		add_gear_stats(ring, false)
		ring = null
