extends CharacterBody2D

const ATTACK_RADIUS: float = 40.0
const PLAYER_BODY_CENTER_OFFSET: Vector2 = Vector2(0.0, -12.0)
const NAVIGATION_TEST_REFRESH_TIME: float = 0.25

@onready var finite_state_machine: FiniteStateMachine = $FiniteStateMachine
@onready var test_sprite: Sprite2D = $TestSprite
@onready var player_detector: Area2D = $PlayerDetector
@onready var navigation_agent: NavigationAgent2D = $NavigationAgent2D
@onready var path_tester: NavigationAgent2D = $NavigationPathTester

	# IK Utils #
@onready var ik_targets: Array[Node] = $IKTargets.get_children()
@onready var hand_target_bounding_box_container: Node2D = $HandTargetBoundingBoxContainer

	# TEST #
@onready var state_name_label: Label = $StateNameLabel

@export_range(0.05, 4.0, 0.05) var move_speed_ratio: float = 1.0

var _navigation_test_refresh_buffer: float = 0.0
var _ik_data: Dictionary = {}
var _paused: bool = false

var next_navigation_position: Vector2 = Vector2.ZERO
var patrol_positions: Array[Vector2] = []
var player_reference: Player

func _ready() -> void:
	
	finite_state_machine.initialize(self)
	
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
	state_name_label.text = finite_state_machine.current_state.name
	_update_ik_targets(delta)

@warning_ignore("unused_parameter")
func _update_ik_targets(delta: float) -> void:
	for i: int in _ik_data.keys():
		var ik_instance: Dictionary = _ik_data[i]
		var global_boundary_rect: Rect2 = Rect2(
			ik_instance.bounding_box.global_position - (ik_instance.bounding_box.shape.size / 2.0),
			ik_instance.bounding_box.shape.size
		)
		if not global_boundary_rect.has_point(ik_instance.marker.global_position): 
			ik_instance.marker.global_position = global_position + ik_instance.marker_initial_position

func _physics_process(delta: float) -> void:
	finite_state_machine.physics_process(delta)
	if _navigation_test_refresh_buffer == NAVIGATION_TEST_REFRESH_TIME: return
	_navigation_test_refresh_buffer = min(_navigation_test_refresh_buffer + delta, NAVIGATION_TEST_REFRESH_TIME)

func can_chase_player() -> bool:
	if not is_instance_valid(player_reference): return false
	if _navigation_test_refresh_buffer == NAVIGATION_TEST_REFRESH_TIME:
		path_tester.target_position = player_reference.global_position + PLAYER_BODY_CENTER_OFFSET
		_navigation_test_refresh_buffer -= NAVIGATION_TEST_REFRESH_TIME
	return path_tester.get_final_position().distance_to(
		player_reference.global_position + PLAYER_BODY_CENTER_OFFSET
	) <= ATTACK_RADIUS

func can_attack_player() -> bool:
	return is_instance_valid(player_reference) and \
	global_position.distance_to(
		player_reference.global_position + PLAYER_BODY_CENTER_OFFSET
	) <= ATTACK_RADIUS

func _on_player_detector_body_entered(body: Node2D) -> void:
	if not body is Player: return
	player_reference = body

func _on_player_detector_body_exited(body: Node2D) -> void:
	if not body is Player: return
	player_reference = null

func set_paused(set_value: bool) -> void:
	_paused = set_value
	if _paused: finite_state_machine.change_state("Pause")

func is_paused() -> bool:
	return _paused
