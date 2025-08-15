extends Weapon

class_name WeaponStaff

var base_projectile = preload("res://Inventory/Items/Projectiles/Projectile.tscn")

@onready var weapon_texture: Sprite2D = $WeaponTexture
@onready var projectile_marker: Marker2D = $ProjectileMarker

@export var projectile : Projectile

func attack():
	if !weapon:
		push_error("tried to attack with no weapon (w staff)")
	update_dmg_values()
	var inst = base_projectile.instantiate()
	for i in total_dmg:
		print("dmg: ", i.value, " (w staff)")
	inst.init(weapon_owner, projectile, total_dmg, weapon.on_hit_effects)
	get_tree().get_root().add_child(inst) # makes child of root scene (level)
	inst.transform = projectile_marker.global_transform
