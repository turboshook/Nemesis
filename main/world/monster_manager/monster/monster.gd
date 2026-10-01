extends CharacterBody2D

const PLAYER_BODY_CENTER_OFFSET: Vector2 = Vector2(0.0, -16.0)
const NAVIGATION_TEST_REFRESH_TIME: float = 0.25
const DEFAULT_COLOR: Color = Color("e5e5e5")
const CHASE_COLOR: Color = Color("d81b2c")
const NO_VIBRATION_POSITION: Vector2 = Vector2(-INF, -INF)

@export_category("Dependencies")
@export var player_reference: Player
@export_category("Config")
@export_range(0.05, 4.0, 0.05) var patrol_speed_ratio: float = 1.0
@export_range(0.05, 4.0, 0.05) var investigate_speed_ratio: float = 1.0
@export_range(0.05, 4.0, 0.05) var chase_speed_ratio: float = 1.0

	# UTILS #
@onready var finite_state_machine: FiniteStateMachine = $FiniteStateMachine
@onready var navigation_agent: NavigationAgent2D = $NavigationAgent2D
@onready var one_shot_animations: AnimationPlayer = $OneShotAnimations
@onready var continuous_animations: AnimationPlayer = $ContinuousAnimations
@onready var chase_player_detector: PlayerDetector2D = $ChasePlayerDetector
@onready var attack_player_detector: PlayerDetector2D = $AttackPlayerDetector

	# BODY #
@onready var eye_sprite: Sprite2D = $Body/EyeSprite
@onready var eye_light: PointLight2D = $Body/EyeLight
@onready var grab_light_pivot: Node2D = $Body/GrabLightPivot
@onready var grab_light: PointLight2D = $Body/GrabLightPivot/GrabLight
@onready var grab_ray_cast: RayCast2D = $Body/GrabLightPivot/GrabRayCast

	# IK Utils #
@onready var skeleton: Skeleton2D = $Skeleton2D
@onready var ik_targets: Array[Node] = $IKTargets.get_children()
@onready var ik_target_bounding_box_container: Node2D = $IKTargetBoundingBoxContainer

	# SFX #
@onready var passive_loop: AudioStreamPlayer2D = $SFX/PassiveLoop
@onready var chitter_loop: AudioStreamPlayer2D = $SFX/ChitterLoop
@onready var legs_loop: AudioStreamPlayer2D = $SFX/LegsLoop
@onready var chase_sting: AudioStreamPlayer2D = $SFX/ChaseSting
@onready var consume_sound: AudioStreamPlayer2D = $SFX/ConsumeSound

	# TEST #
@onready var state_name_label: Label = $StateNameLabel

var _navigation_test_refresh_buffer: float = 0.0
var _ik_data: Dictionary = {}
var _previous_global_position: Vector2 = Vector2.ZERO
var _paused: bool = false

	# State Variables #
var next_navigation_position: Vector2 = Vector2.ZERO
var detected_vibration_position: Vector2 = NO_VIBRATION_POSITION
var detected_vibration_priority: int = 0

	# Process Control Variables #
var _animate_buffer_time: float = 0.0
var _target_animate_buffer_time: float = 0.0
var stop_one_shot_animations: bool = false
#var _light_flicker_time: float = 0.0

	# MonsterManager Injections #
var zone_rect: Rect2 = Rect2(0.0, 0.0, 0.0, 0.0)
var _patrol_positions: Array[Vector2] = []
var _patrol_index: int = 0

func _ready() -> void:
	
	finite_state_machine.initialize(self)
	chase_player_detector.player_body_center_offset = PLAYER_BODY_CENTER_OFFSET
	attack_player_detector.player_body_center_offset = PLAYER_BODY_CENTER_OFFSET
	
	# build IK data
	# ! IMPORTANT !
	# The math works when IK target bounding box scene origins ARE EQUAL TO THE CENTER OF THE RECT.
	var bounding_boxes: Array[Node] = ik_target_bounding_box_container.get_children()
	for i: int in range(ik_targets.size()):
		var ik_instance_dictionary: Dictionary = {}
		var marker: Marker2D = ik_targets[i]
		marker.set_as_top_level(true)
		ik_instance_dictionary["marker"] = marker
		ik_instance_dictionary["marker_initial_offset"] = marker.position
		ik_instance_dictionary["bounding_box"] = bounding_boxes[i]
		ik_instance_dictionary["target_move_tween"] = null
		_ik_data[i] = ik_instance_dictionary
	_ik_data[0]["tween_time"] = 0.1
	_ik_data[1]["tween_time"] = 0.05
	_ik_data[2]["tween_time"] = 0.05
	_ik_data[3]["tween_time"] = 0.1
	_ik_data[4]["tween_time"] = 0.1
	_ik_data[5]["tween_time"] = 0.05
	_ik_data[6]["tween_time"] = 0.025
	
	SignalBus.vibration_created.connect(_on_vibration_detected)
	
	DevUtils.init_command("resetik", reset_ik)

func _process(delta: float) -> void:
	_update_ik_targets()
	_previous_global_position = global_position
	
	state_name_label.text = finite_state_machine.current_state.name
	
	if stop_one_shot_animations: return
	_animate_buffer_time += delta
	if _animate_buffer_time >= _target_animate_buffer_time:
		one_shot_animations.play("Mouth")
		_target_animate_buffer_time = randf_range(1.0, 3.0)
		_animate_buffer_time = 0.0

func _physics_process(delta: float) -> void:
	
	finite_state_machine.physics_process(delta)
	
	if _navigation_test_refresh_buffer == NAVIGATION_TEST_REFRESH_TIME: return
	_navigation_test_refresh_buffer = min(_navigation_test_refresh_buffer + delta, NAVIGATION_TEST_REFRESH_TIME)

func _update_ik_targets() -> void:
	for i: int in _ik_data.keys():
		var ik_instance: Dictionary = _ik_data[i]
		var global_boundary_rect: Rect2 = Rect2(
			ik_instance.bounding_box.global_position - (ik_instance.bounding_box.shape.size / 2.0),
			ik_instance.bounding_box.shape.size
		)
		if not global_boundary_rect.has_point(ik_instance.marker.global_position): 
			var back_direction: Vector2 = global_position.direction_to(_previous_global_position)
			var step_target: Vector2 = global_boundary_rect.get_center() - ((global_boundary_rect.size / 2.0) * back_direction)
			ik_instance.target_move_tween = create_tween()
			ik_instance.target_move_tween.tween_property(ik_instance.marker, "global_position", step_target, ik_instance.tween_time)

func set_patrol_positions(patrol_positions: Array[Vector2]) -> void:
	_patrol_positions = patrol_positions
	_patrol_index = 0

func get_next_patrol_position() -> Vector2:
	if _patrol_positions.size() == 0: return global_position
	if _patrol_index >= _patrol_positions.size() - 1:
		_patrol_index = 0
	else: _patrol_index += 1
	return _patrol_positions[_patrol_index]

func can_see_player() -> bool:
	return chase_player_detector.can_see_player() and not player_reference.is_dead()

func set_paused(set_value: bool) -> void:
	_paused = set_value
	if not _paused: return 
	finite_state_machine.change_state("Pause")

func is_paused() -> bool:
	return _paused

func reset_ik() -> void:
	for i: int in _ik_data.keys():
		var ik_instance: Dictionary = _ik_data[i]
		if not is_instance_valid(ik_instance.target_move_tween): continue
		if ik_instance.target_move_tween.is_running(): 
			ik_instance.target_move_tween.kill()
	for i: int in range(ik_targets.size()):
		var marker: Marker2D = ik_targets[i]
		marker.position = global_position + _ik_data[i]["marker_initial_offset"]
		marker.reset_physics_interpolation()
		for leg: Bone2D in skeleton.get_children():
			leg.apply_rest()
			for child: Node2D in leg.get_children():
				if not child is Bone2D: continue
				child.apply_rest()

func _on_vibration_detected(vibration_position: Vector2, vibration_priority: int) -> void:
	if not zone_rect.has_point(vibration_position): return
	if vibration_priority < detected_vibration_priority: return
	detected_vibration_position = vibration_position
	detected_vibration_priority = vibration_priority
