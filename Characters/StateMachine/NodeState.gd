extends Node

class_name NodeState

@warning_ignore("unused_signal")
signal transition 

@export var character : NPC
@export var animated_sprite : AnimatedSprite2D

func _on_physics_process(_delta : float) -> void:
	pass

func _on_next_transitions() -> void:
	pass

func _on_enter() -> void:
	pass

func _on_exit() -> void:
	pass
