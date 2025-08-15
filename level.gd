extends Node2D

class_name Level

@onready var damage_numbers: Control = $DamageNumbers
@onready var player: Player = $Player

var rng = RandomNumberGenerator.new()

func add_damage_number(damage : int, element : Enums.Element, location : Vector2) -> void:
	var number_node : DamageNumber = preload("res://GUI/DamageNumber.tscn").instantiate()
	number_node.init(str(damage), element)
	damage_numbers.add_child(number_node)
	number_node.global_position = location + Vector2(rng.randf_range(-40.0, 0.0), rng.randf_range(-40.0, 0.0))
