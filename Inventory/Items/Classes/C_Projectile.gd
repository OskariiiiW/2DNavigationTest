extends Resource

class_name Projectile

@export var name : String
@export var speed : float
@export var duration : float # projectile lifespan
@export var is_piercing : bool # if can go through objects
@export var knockback : float
@export var trail : ParticleProcessMaterial
@export var impact : ParticleProcessMaterial
