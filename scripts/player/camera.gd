extends Camera2D
@export var target: Node2D
@export var weight: int = 32

func _physics_process(delta: float) -> void:
	var center = target.global_position
	var mouse_pos = get_viewport().get_mouse_position() - Vector2(get_viewport().size / 2)
	
	# Clamp to screen max size
	mouse_pos = mouse_pos.min(get_viewport().size)
	
	position = Vector2().lerp(mouse_pos.normalized() * weight, mouse_pos.length() / 1000)
