class_name Minion
extends CharacterBody2D

@export var speed: int = 75
@onready var nav_agent = $NavigationAgent2D
@onready var root = Globals.root

var og_dist: int = 40
var min_distance: int = og_dist 
var target: Node2D
var frozen: bool = false

func _physics_process(delta: float) -> void:
	if frozen:
		return
	_make_path()
	var dest = nav_agent.get_next_path_position()
	
	if dest.distance_to(self.global_position) < 5:
		velocity *= 0
		return
		
	var dir = to_local(dest).normalized()
	var new_velocity = dir * speed
	
	nav_agent.set_velocity(new_velocity)


func _make_path() -> void:
	if not is_instance_valid(target):
		target = root.get_node("Player")
		min_distance = og_dist
	
	var dir = self.global_position.direction_to(target.global_position)
	var dist = self.global_position.distance_to(target.global_position)
	
	if dist > min_distance:
		nav_agent.target_position = (target.global_position - dir * min_distance)
	elif dist <= min_distance:
		nav_agent.target_position = (self.global_position - (dir) * (min_distance - dist))

func _on_navigation_agent_2d_velocity_computed(safe_velocity: Vector2) -> void:
	velocity = velocity.lerp(safe_velocity, 0.4)
	move_and_slide()
