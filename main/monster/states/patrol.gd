extends FSMState

func enter() -> void:
	if state_parent.patrol_positions.size() == 0: return
	state_parent.navigation_agent.set_target_position(
		state_parent.patrol_positions.pick_random()
	)
	state_parent.chitter_loop.play(randf_range(0.0, state_parent.chitter_loop.stream.get_length()))
	state_parent.legs_loop.play(randf_range(0.0, state_parent.legs_loop.stream.get_length()))
	

func physics_process(_delta: float) -> String:
	if state_parent.detected_vibration_position != state_parent.NO_VIBRATION_POSITION: return "Investigate"
	if state_parent.navigation_agent.is_navigation_finished(): return "Idle"
	
	state_parent.next_navigation_position = state_parent.navigation_agent.get_next_path_position()
	var direction: Vector2 = (
		state_parent.next_navigation_position - state_parent.global_position
	).normalized()
	state_parent.set_velocity(direction * Global.PlayerConstants.BASE_MOVE_SPEED * (state_parent.move_speed_ratio * 0.75))
	state_parent.move_and_slide()
	
	if state_parent.chase_player_detector.can_see_player(): return "Chase"
	
	return ""

func exit() -> void:
	state_parent.chitter_loop.stop()
	state_parent.legs_loop.stop()



