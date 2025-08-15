extends CharacterBody2D

class_name NPC

@onready var weapon_container: Node2D = $WeaponContainer
@onready var navigation_agent: NavigationAgent2D = $NavigationAgent2D

@export var target : Node2D # testing only??
@export var state_machine : NodeStateMachine

@export var stats_component : StatsComponent
@export var base_stats : BaseStats

@export var dialogue : NpcDialogue

@export var inv : InventoryData

var speed = 50.0
var is_active : bool
var is_pushed : bool

var last_direction : Enums.Direction = Enums.Direction.DOWN #default direction

func _ready() -> void:
	if base_stats:
		stats_component.base = base_stats
		stats_component._ready() # inits the total values
	else:
		push_error("NPC missing base_stats (npc)")
	#if target:
	#	state_machine.transition_to("Follow")

func follow(new_target : CharacterBody2D) -> void:
	target = new_target
	state_machine.transition_to("Follow")

func unfollow() -> void:
	target = null
	state_machine.transition_to("Idle")

func interact(caller : CharacterBody2D) -> void:
	if dialogue:
		if caller is Player:
			caller.gui.init_dialogue(self, dialogue)
		else:
			print("caller is not player (npc)")
	else:
		print("npc missing dialogue or other interact action (npc)")

func push(direction : Vector2): # collision with player (able to push)
	is_pushed = true
	velocity = direction
	await get_tree().create_timer(0.5).timeout
	is_pushed = false

func _physics_process(_delta: float) -> void:
	if target:
		weapon_container.look_at(target.global_position)

func _on_navigation_agent_2d_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = safe_velocity

func _on_stats_component_damage_taken(dmg: Variant, element: Variant) -> void:
	var level_call = get_tree().get_nodes_in_group("Level") # should this be called in _ready instead??
	var level = level_call[0]
	if level is Level:
		level.add_damage_number(dmg, element, global_position)
		level.player.gui.add_message(str(base_stats.name, " took ", roundi(dmg), " damage"), 2, "")
