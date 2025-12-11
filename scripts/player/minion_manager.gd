class_name MinionManager
extends Node2D

@onready var marker: PackedScene = preload("res://entities/player/marker.tscn")
@onready var root = Globals.root
@onready var click_timer: Timer = $ClickTimer
@onready var drag: ShapeCast2D = $Drag
@export var minion_instance: PackedScene
@export var player: CharacterBody2D

var offset = 20
var minions: Dictionary[Minion, int] = {}
var selected_minions: Dictionary[Minion, int] = {}
var _temp_targets: Array[Node2D]

var click_start_pos: Vector2
var is_dragging := false
var drag_threshold := 10.0   # pixels before we call it a drag
var click_time = 0.20

func spawn_minion():
	var new_minion = minion_instance.instantiate() as Minion
	var rng = Globals.rng
	var offset = Vector2(rng.randi_range(-offset, offset), rng.randi_range(-offset, offset))
	new_minion.target = player
	new_minion.position = player.global_position + offset
	add_child(new_minion)
	minions[new_minion] = 0

func remove_minion(to_remove: Minion):
	minions.erase(to_remove)
	to_remove.queue_free()

func command_minions(target: Node2D):
	# If none are selected, command all
	if len(selected_minions) <= 0:
		selected_minions = minions.duplicate_deep()
		
	for i in selected_minions.keys():
		var minion_instance = i as Minion
		minion_instance.target = target
		minion_instance.min_distance = 0
		
func recall_all_minions():
	for i in minions.keys():
		var minion_instance = i as Minion
		minion_instance.target = player
		minion_instance.min_distance = minion_instance.og_dist
	
func spawn_marker(mouse_pos: Vector2) -> AnimatedSprite2D:
	var _temp_target = marker.instantiate() as AnimatedSprite2D
	_temp_target.position = mouse_pos
	root.get_node("MarkerSpot").add_child(_temp_target)
	_temp_target.play()
	_temp_targets.append(_temp_target)
	return _temp_target

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		
		# CLICK START
		if event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
			click_start_pos = get_global_mouse_position()
			is_dragging = false

		# CLICK END
		elif event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
			if not is_dragging and click_timer.get_time_left() > 0:
				on_click()
			else:
				on_drag_end(get_global_mouse_position())
				
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		# Only count as drag if we pass movement threshold
		if not is_dragging and event.position.distance_to(click_start_pos) > drag_threshold and click_timer.get_time_left() <= 0:
			is_dragging = true
			on_drag_start(get_global_mouse_position())

		if is_dragging:
			on_drag_move(get_global_mouse_position())

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("interact"):
		spawn_minion()
		
	if Input.is_action_just_pressed("click"):
		click_timer.start(click_time)
		
	if Input.is_action_just_pressed("recall"):
		recall_all_minions()

func adjust_drag_shape(vector1: Vector2, vector2: Vector2):
	var top_left = vector1.min(vector2)
	var bottom_right = vector1.max(vector2)
	drag.shape.size = abs(bottom_right - top_left)
	drag.position = to_local(top_left) + (drag.shape.size/2)
	
func get_minions_in_area():
	for i in range(drag.get_collision_count()):
		var minion = drag.get_collider(i) as Minion
		selected_minions[minion] = 0
		
func on_drag_start(pos: Vector2):
	adjust_drag_shape(pos, click_start_pos)
	drag.show()

func on_drag_move(pos: Vector2):
	adjust_drag_shape(pos, click_start_pos)
	
func on_drag_end(pos: Vector2):
	adjust_drag_shape(pos, click_start_pos)
	selected_minions.clear()
	get_minions_in_area()
	drag.hide()
	
	
func on_click():
	var mouse_pos = get_global_mouse_position()
	var mark = spawn_marker(mouse_pos)
	command_minions(mark)
	
