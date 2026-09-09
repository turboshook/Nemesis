extends CharacterBody2D

@onready var test_sprite: Sprite2D = $TestSprite
@onready var player_detector: Area2D = $PlayerDetector
@onready var navigation_agent_2d: NavigationAgent2D = $NavigationAgent2D

	# IK Utils #
@onready var ik_targets: Array[Node] = $IKTargets.get_children()
@onready var hand_target_bounding_box_container: Node2D = $HandTargetBoundingBoxContainer

@export_range(0.05, 4.0, 0.05) var move_speed_ratio: float = 1.0

var _state_machine: CallbackStateMachine
var _player_reference: Player
var _next_navigation_position: Vector2 = Vector2.ZERO
var _navigation_refresh_buffer: float = 0.0
var _ik_data: Dictionary = {}
var _paused: bool = false

var patrol_positions: Array[Vector2] = []

func _ready() -> void:
	
	# TODO will almost definitely want to replace this with FiniteStateMachine
	# as it gets more complex
	_state_machine = CallbackStateMachine.new()
	_state_machine.add_state(_idle)
	_state_machine.add_state(_patrol, _enter_patrol)
	_state_machine.add_state(_chase)
	_state_machine.add_state(_watch)
	_state_machine.add_state(_attack, _enter_attack)
	_state_machine.add_state(_pause)
	_state_machine.set_initial_state(_idle)
	
	# build IK data
	var bounding_boxes: Array[Node] = hand_target_bounding_box_container.get_children()
	for i: int in range(ik_targets.size()):
		var ik_instance_dictionary: Dictionary = {}
		var marker: Marker2D = ik_targets[i]
		marker.set_as_top_level(true)
		ik_instance_dictionary["marker"] = marker
		ik_instance_dictionary["marker_initial_position"] = marker.position
		ik_instance_dictionary["bounding_box"] = bounding_boxes[i]
		_ik_data[i] = ik_instance_dictionary
	
	player_detector.body_entered.connect(_on_player_detector_body_entered)
	player_detector.body_exited.connect(_on_player_detector_body_exited)

func _process(delta: float) -> void:
	_update_ik_targets(delta)

func _physics_process(delta: float) -> void:
	_state_machine.update(delta)

@warning_ignore("unused_parameter")
func _update_ik_targets(delta: float) -> void:
	for i: int in _ik_data.keys():
		var ik_instance: Dictionary = _ik_data[i]
		var global_boundary_rect: Rect2 = Rect2(
			ik_instance.bounding_box.global_position - (ik_instance.bounding_box.shape.size/2.0),
			ik_instance.bounding_box.shape.size
		)
		if not global_boundary_rect.has_point(ik_instance.marker.global_position): 
			ik_instance.marker.global_position = global_position + ik_instance.marker_initial_position

func _idle(_delta: float) -> void:
	if _paused: return
	if _state_machine.get_state_process_time() >= 1.0:
		_state_machine.change_state(_patrol)
	elif _can_chase(): 
		_state_machine.change_state(_chase)

func _enter_patrol() -> void:
	if patrol_positions.size() == 0: return
	navigation_agent_2d.set_target_position(patrol_positions.pick_random())

func _patrol(_delta: float) -> void:
	_next_navigation_position = navigation_agent_2d.get_next_path_position()
	var direction: Vector2 = (_next_navigation_position - global_position).normalized()
	set_velocity(direction * Global.PlayerConstants.BASE_MOVE_SPEED * move_speed_ratio)
	move_and_slide()
	
	if _can_chase():
		_state_machine.change_state(_chase)
	elif navigation_agent_2d.is_target_reached():
		_state_machine.change_state(_idle)

func _can_chase() -> bool:
	return is_instance_valid(_player_reference) and navigation_agent_2d.is_target_reachable()

func _chase(delta: float) -> void:

	#if not is_instance_valid(_player_reference): 
		#_state_machine.change_state(_idle)
		#return
	
	_next_navigation_position = navigation_agent_2d.get_next_path_position()
	var direction: Vector2 = (_next_navigation_position - global_position).normalized()
	set_velocity(direction * Global.PlayerConstants.BASE_MOVE_SPEED * move_speed_ratio)
	move_and_slide()
	
	if _target_within_range(_player_reference.global_position):
		_state_machine.change_state(_attack)
		return
	
	_navigation_refresh_buffer += delta
	if _navigation_refresh_buffer <= 0.5: return
	_navigation_refresh_buffer -= 0.5
	navigation_agent_2d.set_target_position(_player_reference.global_position - Vector2(0.0, 12.0))
	
	if navigation_agent_2d.is_target_reachable(): return
	_state_machine.change_state(_watch)

func _watch(delta: float) -> void:
	if _state_machine.get_state_process_time() <= 3.0: return
	_state_machine.change_state(_patrol)
	if is_instance_valid(_player_reference): 
		_navigation_refresh_buffer += delta
		if _navigation_refresh_buffer <= 0.5: return
		_navigation_refresh_buffer -= 0.5
		navigation_agent_2d.set_target_position(_player_reference.global_position - Vector2(0.0, 12.0))
		if not navigation_agent_2d.is_target_reachable(): return
		_state_machine.change_state(_chase)

# TODO potentially refactor to leverage NavigationAgent2D.path_desired_distance instead?
func _target_within_range(target_position: Vector2) -> bool:
	return global_position.distance_to(target_position) <= 30.0

func _enter_attack() -> void:
	print("attacking!")

func _attack(_delta: float) -> void:
	if _state_machine.get_state_process_time() <= 1.0: return
	_state_machine.change_state(_idle)

func _pause(_delta: float) -> void:
	if _paused: return
	_state_machine.change_state(_idle)

func _on_player_detector_body_entered(body: Node2D) -> void:
	if not body is Player: return
	_player_reference = body
	navigation_agent_2d.set_target_position(_player_reference.global_position - Vector2(0.0, 12.0))

func _on_player_detector_body_exited(body: Node2D) -> void:
	if not body is Player: return
	navigation_agent_2d.set_target_position(_player_reference.global_position - Vector2(0.0, 12.0))
	_player_reference = null

func set_paused(set_value: bool) -> void:
	_paused = set_value
	if _paused: _state_machine.change_state(_pause)
