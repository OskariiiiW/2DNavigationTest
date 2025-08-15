extends NodeState

@export var navigation_agent : NavigationAgent2D
@export var follow_distance : int

var target : CharacterBody2D

func _ready() -> void:
	navigation_agent.velocity_computed.connect(on_safe_velocity_computed)
	
func set_movement_target() -> void:
	navigation_agent.target_position = target.global_position

func _on_physics_process(_delta : float) -> void:
	if target:
		var velocity : Vector2
		if character.position.distance_to(target.global_position) > follow_distance:
			set_movement_target()
			var target_position : Vector2 = navigation_agent.get_next_path_position()
			var target_direction : Vector2 = character.global_position.direction_to(target_position)
			#animated_sprite.flip.h = target_direction.x < 0 # if only 1 animation
			velocity = target_direction * character.speed

		if velocity == Vector2.ZERO:
			if character.last_direction == Enums.Direction.LEFT:
				animated_sprite.play("idle_left")
			elif character.last_direction == Enums.Direction.UP:
				animated_sprite.play("idle_up")
			elif character.last_direction == Enums.Direction.RIGHT:
				animated_sprite.play("idle_right")
			elif character.last_direction == Enums.Direction.DOWN:
				animated_sprite.play("idle_down")
		elif velocity.x < 0 and velocity.y <= 0:
			character.last_direction = Enums.Direction.LEFT
			animated_sprite.play("move_left")
		elif velocity.x < 0 and velocity.y > 0: # possible 8-dir movement
			character.last_direction = Enums.Direction.LEFT
			animated_sprite.play("move_left")
		elif velocity.x > 0 and velocity.y <= 0:
			character.last_direction = Enums.Direction.RIGHT
			animated_sprite.play("move_right")
		elif velocity.x > 0 and velocity.y > 0: # possible 8-dir movement
			character.last_direction = Enums.Direction.RIGHT
			animated_sprite.play("move_right")
		elif velocity.x == 0 and velocity.y < 0:
			character.last_direction = Enums.Direction.UP
			animated_sprite.play("move_up")
		elif velocity.x == 0 and velocity.y > 0:
			character.last_direction = Enums.Direction.DOWN
			animated_sprite.play("move_down")

		if navigation_agent.avoidance_enabled:
			navigation_agent.velocity = velocity
		else:
			character.velocity = velocity
			character.move_and_slide()

func on_safe_velocity_computed(safe_velocity: Vector2) -> void:
	character.velocity = safe_velocity
	character.move_and_slide()

func _on_next_transitions() -> void:
	if navigation_agent.is_navigation_finished():
		character.velocity = Vector2.ZERO
		transition.emit("Idle")

func _on_enter() -> void:
	#animated_sprite.play("walk") # how to define direction?
	target = character.target

func _on_exit() -> void:
	#animated_sprite.stop()
	target = null
