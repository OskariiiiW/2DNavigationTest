extends Area2D

@onready var trail: GPUParticles2D = $Trail
@onready var impact: GPUParticles2D = $Impact
@onready var timer: Timer = $Timer

var projectile : Projectile
var projectile_owner : CharacterBody2D
var damage : Array[ElementDmg]
var on_hit_effects : Array[Effect]
var speed : float # might make the phys_process call slightly faster

func _ready() -> void:
	trail.process_material = projectile.trail
	impact.process_material = projectile.impact
	speed = projectile.speed
	timer.wait_time = projectile.duration
	timer.start()

func init(caller : CharacterBody2D, new_projectile : Projectile, dmg : Array[ElementDmg], effects: Array[Effect]):
	damage = dmg#.duplicate()
	on_hit_effects = effects.duplicate()
	projectile_owner = caller
	projectile = new_projectile

func _physics_process(_delta):
	position += transform.x * speed

func handle_freeing(collided : bool):
	if collided:
		impact.emitting = true # if collided, creates impact
	trail.emitting = false
	await get_tree().create_timer(1).timeout
	queue_free()

func _on_timer_timeout() -> void:
	handle_freeing(false)

func _on_body_entered(body: Node2D) -> void:
	if body is TileMapLayer:
		handle_freeing(true)
	else:
		if body != projectile_owner:
			if body.is_in_group("Damageable"):
				if body is Prop:
					for i in damage:
						body.props_component.damage(i) # damage
					# props cannot be debuffed
				elif body is CharacterBody2D:
					for i in damage:
						body.stats_component.damage(i) # damage
					for i in on_hit_effects:
						body.stats_component.handle_buff(i, true)
				else:
					print("projectile collision target weird")
		#print("collision with " + str(body))
