extends FSMState

var _navigation_finished_buffer: float = 0.0
var _wait_target: float = 0.0

func enter() -> void:
	create_tween().tween_property(
		state_parent.eye_light, "scale", Vector2.ONE, 0.5
	)
	state_parent.chitter_loop.play(randf_range(0.0, state_parent.chitter_loop.stream.get_length()))
	state_parent.legs_loop.play(randf_range(0.0, state_parent.legs_loop.stream.get_length()))
	state_parent.navigation_agent.target_position = state_parent.detected_vibration_position
	state_parent.detected_vibration_position = state_parent.NO_VIBRATION_POSITION
	_navigation_finished_buffer = 0.0
	_wait_target = randf_range(3.0, 6.0)

func physics_process(delta: float) -> String:
	
	# if a new vibration is detected, investigate it
	if state_parent.detected_vibration_position != state_parent.NO_VIBRATION_POSITION:
		state_parent.navigation_agent.target_position = state_parent.detected_vibration_position
		state_parent.detected_vibration_position = state_parent.NO_VIBRATION_POSITION
		_navigation_finished_buffer = 0.0
	
	if state_parent.can_see_player(): return "Chase"
	
	if state_parent.navigation_agent.is_navigation_finished(): 
		state_parent.chitter_loop.stop()
		state_parent.legs_loop.stop()
		_navigation_finished_buffer += delta
		if _navigation_finished_buffer <= 2.0: return ""
		return "Idle"
	
	state_parent.next_navigation_position = state_parent.navigation_agent.get_next_path_position()
	var direction: Vector2 = (
		state_parent.next_navigation_position - state_parent.global_position
	).normalized()
	state_parent.set_velocity(direction * Global.PlayerConstants.BASE_MOVE_SPEED * state_parent.investigate_speed_ratio)
	state_parent.move_and_slide()
	
	return ""

func exit() -> void:
	state_parent.detected_vibration_priority = 0
