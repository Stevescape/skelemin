class_name HealthCompoent
extends Node

@export var max_health: int
@export var hurtbox: CollisionShape2D
@export var healthbar: ProgressBar

var current_health: int

func _ready() -> void:
	current_health = max_health
	
func take_damage(damage: int):
	current_health -= damage
	
func heal(amount: int):
	current_health += amount

func update_healthbar():
	pass
