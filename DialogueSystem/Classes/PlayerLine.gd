extends Resource

class_name PlayerLine

@export var id : String					# id to lock/unlock player lines
@export var content : String 			# player line
@export var npc_line : DialogueLine 	# npc reply
@export var already_said : bool 		# to "gray out" text if already said once
@export var is_locked : bool 			# if player can use this option
