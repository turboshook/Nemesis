extends FSMState

var _watch_time: float 
var _navigation_refresh_buffer: float = 0.0

func enter() -> void:
	create_tween().tween_property(
		state_parent.eye_light, "scale", Vector2.ONE, 0.5
	)
	state_parent.eye_sprite.self_modulate = state_parent.CHASE_COLOR
	state_parent.eye_light.color = state_parent.CHASE_COLOR
	state_parent.navigation_agent.set_target_position(
		state_parent.player_reference.global_position + state_parent.PLAYER_BODY_CENTER_OFFSET
	)
	state_parent.chitter_loop.play(randf_range(0.0, state_parent.chitter_loop.stream.get_length()))
	state_parent.legs_loop.play(randf_range(0.0, state_parent.legs_loop.stream.get_length()))
	state_parent.chase_sting.play()
	_watch_time = 0.0
	_navigation_refresh_buffer = 0.0

func physics_process(delta: float) -> String:
	
	if state_parent.attack_player_detector.can_see_player(): return "Attack"
	if state_parent.navigation_agent.is_navigation_finished(): 
		state_parent.chitter_loop.stop()
		state_parent.legs_loop.stop()
		_watch_time += delta
		if _watch_time <= 3.0: return ""
		return "Idle"
	
	state_parent.next_navigation_position = state_parent.navigation_agent.get_next_path_position()
	var direction: Vector2 = (
		state_parent.next_navigation_position - state_parent.global_position
	).normalized()
	state_parent.set_velocity(direction * Global.PlayerConstants.BASE_MOVE_SPEED * state_parent.chase_speed_ratio)
	state_parent.move_and_slide()
	
	_navigation_refresh_buffer += delta
	if _navigation_refresh_buffer < 0.25: return "" 
	_navigation_refresh_buffer -= 0.25
	if state_parent.global_position.distance_to(state_parent.player_reference.global_position + state_parent.PLAYER_BODY_CENTER_OFFSET) >= 144.0: return "" 
	state_parent.navigation_agent.set_target_position(
		state_parent.player_reference.global_position + state_parent.PLAYER_BODY_CENTER_OFFSET
	)
	return ""

func exit() -> void:
	_navigation_refresh_buffer = 0.0
	state_parent.chitter_loop.stop()
	state_parent.legs_loop.stop()



