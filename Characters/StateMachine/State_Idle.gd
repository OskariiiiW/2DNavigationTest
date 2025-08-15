extends NodeState

@onready var idle_state_timer = Timer.new()

@export var idle_state_timer_interval : float

var idle_state_timeout : bool

func _ready() -> void:
	idle_state_timer.wait_time = idle_state_timer_interval
	idle_state_timer.timeout.connect(on_idle_state_timeout)
	add_child(idle_state_timer)

func _on_physics_process(_delta : float) -> void:
	character.move_and_slide()

func _on_next_transitions() -> void:
	if idle_state_timeout:
		transition.emit("Walk")

func _on_enter() -> void:
	if character.last_direction == Enums.Direction.LEFT:
		animated_sprite.play("idle_left")
	elif character.last_direction == Enums.Direction.UP:
		animated_sprite.play("idle_up")
	elif character.last_direction == Enums.Direction.RIGHT:
		animated_sprite.play("idle_right")
	elif character.last_direction == Enums.Direction.DOWN:
		animated_sprite.play("idle_down")
	idle_state_timeout = false
	idle_state_timer.start()

func _on_exit() -> void:
	#animated_sprite.stop() #useless?? bc will instantly start playing new animation
	idle_state_timer.stop()

func on_idle_state_timeout() -> void:
	#idle_state_timeout = true
	print("npc timer timeout")
