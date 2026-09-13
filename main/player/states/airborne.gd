extends FSMState

var _prev_velocity: Vector2

func enter() -> void:
	state_parent.animations.play("Fall")
	_prev_velocity = state_parent.velocity

func physics_process(delta: float) -> String:
	state_parent.horizontal_input = Input.get_axis("input_left", "input_right")
	state_parent.update_body_face(state_parent.horizontal_input)
	if state_parent.horizontal_input != 0.0:
		state_parent.apply_move_acceleration(delta)
	else: state_parent.apply_move_friction(delta)
	state_parent.apply_gravity(delta)
	state_parent.move_and_slide()
	if state_parent.is_on_ceiling(): state_parent.velocity.y = 0.0
	if state_parent.ledge_detected(): 
		if state_parent.character_body_pick_up_manager_2d.is_body_picked_up(): return ""
		return "LedgeGrab"
	if state_parent.is_on_floor(): 
		state_parent.land_sound.pitch_scale = randf_range(0.9, 1.0)
		state_parent.land_sound.play()
		if _prev_velocity.y >= Global.PlayerConstants.HARD_LANDING_THRESHOLD:
			return "HardLand"
		else: return "Idle"
	_prev_velocity = state_parent.velocity
	return ""

@warning_ignore("unused_parameter")
func input(event: InputEvent) -> String:
	if event.is_action_pressed("input_up") and state_parent.can_climb(): return "Climb"
	if event.is_action_pressed("action_1"): 
		if state_parent.character_body_pick_up_manager_2d.is_body_picked_up():
			return "ChargeThrow"
		elif state_parent.character_body_pick_up_manager_2d.grab_component_detected():
			state_parent.character_body_pick_up_manager_2d.attempt_grab()
		else: state_parent.attempt_interact()
	return ""
