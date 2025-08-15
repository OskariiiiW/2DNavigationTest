extends Resource

class_name DialogueLine

@export var id_to_lock : String # Locks player lines with corresponding id
@export var id_to_unlock : String # Unlocks player lines with corresponding id
@export var content : String 		# npc line
@export var player_lines : Array[PlayerLine] # player choises
@export var can_exit : bool = true 	# if "close" button visible and player can exit dialogue
@export var closes_dialogue : bool
#@export var mood : int 			# for changing npc sprite to show reaction/emotion
