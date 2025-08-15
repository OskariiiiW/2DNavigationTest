extends CharacterBody2D

class_name Player

@onready var animated_sprite = $AnimatedSprite2D
@onready var weapon_container = $WeaponContainer
@onready var ray_cast: RayCast2D = $RayCast2D
@onready var hitbox: Area2D = $HitboxComponent
@onready var camera: Camera2D = $Camera2D
@onready var gui: GUI = $GUI

@export var inv : InventoryData
@export var stats_component : StatsComponent

const SPEED = 300.0
const DODGE_VELOCITY : float = 1.8
var speed_mult : float = 1
var base_dodge_cost : float = 30.0

var player_state : Enums.State
var last_direction : Enums.Direction = Enums.Direction.DOWN #default direction
var can_move : bool = true
var can_attack : bool = true

const PUSH_FORCE = 20.0 #15.0
const MIN_PUSH_FORCE = 60.0 #10.0

const CAMERA_ZOOM_SPEED : float = 0.1
const MAX_CAMERA_ZOOM : Vector2 = Vector2(5, 5)
const MIN_CAMERA_ZOOM : Vector2 = Vector2(1, 1)

func set_state(state : Enums.State):
	if player_state != state:
		player_state = state
		if state == Enums.State.DODGE: # DODGE
			can_move = false
			velocity = velocity * DODGE_VELOCITY
			hitbox.monitorable = false 					#maybe make timers skillbased?
			await get_tree().create_timer(0.2).timeout 	# duration of dodge "animation"
			can_move = true
			speed_mult -= 0.6
			await get_tree().create_timer(0.5).timeout # duration of speed debuff
			speed_mult += 0.6
			hitbox.monitorable = true
			set_state(Enums.State.MOVING)
		elif state == Enums.State.DIALOGUE: # DIALOGUE
			print("Dialogue state (player)")
			can_move = false
			can_attack = false
		elif state == Enums.State.IDLE: # IDLE
			print("Idle state (player)")
			can_move = true
			can_attack = true
		elif state == Enums.State.DEFEATED:
			print("Defeated state (player)")
			can_move = false
			can_attack = false

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("interact"):
		if can_move:
			if ray_cast.is_colliding():
				var obj = ray_cast.get_collider()
				print(obj.name, " (player_character)")
				if obj.is_in_group("Interactable"):
					print("try interact (player)")
					obj.interact(self)
	
	if Input.is_action_just_pressed("dodge"):
		if can_move:
			if velocity and stats_component.stamina >= base_dodge_cost:
				set_state(Enums.State.DODGE)
			else:
				gui.notifications.add_message("Not enough stamina to dodge", 4, "Red")
				# 0 = all, 1 = dialogue, 2 = battle, 3 = misc, 4 = system

	if Input.is_action_just_pressed("sheathe"):
		weapon_container.hide()

	if can_move:
		var direction = Input.get_vector("move_left", "move_right", "move_up", "move_down")
		if direction.x == 0 and direction.y == 0:
			set_state(Enums.State.IDLE)
		elif player_state != Enums.State.DODGE:
			set_state(Enums.State.MOVING)
		if direction.x < 0 and direction.y <= 0:
			last_direction = Enums.Direction.LEFT
			ray_cast.target_position.x = -40
			ray_cast.target_position.y = 0
		elif direction.x < 0 and direction.y > 0: # possible 8-dir movement
			last_direction = Enums.Direction.LEFT
		elif direction.x > 0 and direction.y <= 0:
			last_direction = Enums.Direction.RIGHT
			ray_cast.target_position.x = 40
			ray_cast.target_position.y = 0
		elif direction.x > 0 and direction.y > 0: # possible 8-dir movement
			last_direction = Enums.Direction.RIGHT
		elif direction.x == 0 and direction.y < 0:
			last_direction = Enums.Direction.UP
			ray_cast.target_position.x = 0
			ray_cast.target_position.y = -40
		elif direction.x == 0 and direction.y > 0:
			last_direction = Enums.Direction.DOWN
			ray_cast.target_position.x = 0
			ray_cast.target_position.y = 40
		velocity = direction * SPEED * speed_mult
	#elif is_in_dialogue: # resets velocity if dialogue started while moving
	else:
		velocity = Vector2.ZERO
		if player_state != Enums.State.DIALOGUE:
			set_state(Enums.State.IDLE)

	weapon_container.look_at(get_global_mouse_position())

	move_and_slide()

	play_anim() # movement/idle animation
	
	for i in get_slide_collision_count():
		var c = get_slide_collision(i)
		if c.get_collider() is CharacterBody2D:
			var push_force = (PUSH_FORCE * velocity.length() / SPEED) + MIN_PUSH_FORCE
			c.get_collider().push(-c.get_normal() * push_force)

func play_anim():
	if player_state == Enums.State.IDLE:
		if last_direction == Enums.Direction.LEFT:
			animated_sprite.play("idle_left")
		elif last_direction == Enums.Direction.UP:
			animated_sprite.play("idle_up")
		elif last_direction == Enums.Direction.RIGHT:
			animated_sprite.play("idle_right")
		elif last_direction == Enums.Direction.DOWN:
			animated_sprite.play("idle_down")
	elif player_state != Enums.State.DEFEATED:
		if last_direction == Enums.Direction.LEFT:
			animated_sprite.play("move_left")
		elif last_direction == Enums.Direction.UP:
			animated_sprite.play("move_up")
		elif last_direction == Enums.Direction.RIGHT:
			animated_sprite.play("move_right")
		elif last_direction == Enums.Direction.DOWN:
			animated_sprite.play("move_down")
	else:
		pass
		# stop animation / death animation

func _on_gui_mouse_clicked(button: Variant) -> void:
	if button == 1:
		if can_attack:
			if weapon_container.visible:
				if weapon_container.get_child_count() > 0:
					if weapon_container.get_child(0) is Weapon:
						weapon_container.get_child(0).attack()
			else:
				weapon_container.show()
	elif button == 3:
		if player_state != Enums.State.DIALOGUE:
			if camera.zoom < MAX_CAMERA_ZOOM:
				camera.zoom += Vector2(CAMERA_ZOOM_SPEED, CAMERA_ZOOM_SPEED)
	elif button == 4:
		if player_state != Enums.State.DIALOGUE:
			if camera.zoom > MIN_CAMERA_ZOOM:
				camera.zoom -= Vector2(CAMERA_ZOOM_SPEED, CAMERA_ZOOM_SPEED)

func _on_stats_component_damage_taken(dmg: Variant, _element: Variant) -> void:
	gui.add_message(str("You took ", roundi(dmg), " damage"), 2, "")
