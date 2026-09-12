extends FSMState

var _navigation_refresh_buffer: float = 0.0

func enter() -> void:
	_navigation_refresh_buffer = 0.0
	state_parent.navigation_agent.set_target_position(
		state_parent.player_reference.global_position - Vector2(0.0, 12.0)
	)
	state_parent.chitter_loop.play(randf_range(0.0, state_parent.chitter_loop.stream.get_length()))
	state_parent.legs_loop.play(randf_range(0.0, state_parent.legs_loop.stream.get_length()))

func physics_process(delta: float) -> String:
	
	state_parent.next_navigation_position = state_parent.navigation_agent.get_next_path_position()
	var direction: Vector2 = (
		state_parent.next_navigation_position - state_parent.global_position
	).normalized()
	state_parent.set_velocity(direction * Global.PlayerConstants.BASE_MOVE_SPEED * state_parent.move_speed_ratio)
	state_parent.move_and_slide()
	
	if state_parent.can_attack_player(): return "Attack"
	elif not state_parent.can_chase_player(): return "Watch"
	
	_navigation_refresh_buffer += delta
	if _navigation_refresh_buffer > 0.25 and is_instance_valid(state_parent.player_reference): 
		_navigation_refresh_buffer -= 0.25
		state_parent.navigation_agent.set_target_position(
			state_parent.player_reference.global_position - Vector2(0.0, 12.0)
		)
	return ""

func exit() -> void:
	_navigation_refresh_buffer = 0.0
	state_parent.chitter_loop.stop()
	state_parent.legs_loop.stop()



