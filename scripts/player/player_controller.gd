extends CharacterBody2D

@export var speed: int = 100

func get_input() -> Vector2:
	return Input.get_vector("left", "right", "up", "down")
	
func move() -> void:
	var dir = get_input()
	velocity = velocity.lerp(dir * speed, 0.7)
	move_and_slide()
	
func _physics_process(delta: float) -> void:
	move()
