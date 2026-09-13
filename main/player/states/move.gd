extends FSMState

var _footstep_time: float = 0.0

func enter() -> void:
	_footstep_time = 0.15
	state_parent.animations.play("Move")

func physics_process(delta: float) -> String:
	state_parent.horizontal_input = Input.get_axis("input_left", "input_right")
	state_parent.update_body_face(state_parent.horizontal_input)
	state_parent.apply_move_acceleration(delta)
	state_parent.move_and_slide()
	
	_footstep_time += delta
	if _footstep_time >= 0.3:
		state_parent.footstep_sound.pitch_scale = randf_range(1.15, 1.25)
		state_parent.footstep_sound.play()
		_footstep_time -= 0.3
	
	if not state_parent.horizontal_input != 0.0: return "Idle"
	if not state_parent.is_on_floor(): return "Airborne"
	if state_parent.is_holding_interaction(): return "HoldInteraction"
	return ""

func input(event: InputEvent) -> String:
	if event.is_action_pressed("input_down"): return "Crouch"
	if event.is_action_pressed("input_up") and state_parent.can_climb(): return "Climb"
	if event.is_action_pressed("action_0"): return "Jump"
	if event.is_action_pressed("action_1"): 
		if state_parent.character_body_pick_up_manager_2d.is_body_picked_up():
			return "ChargeThrow"
		elif state_parent.character_body_pick_up_manager_2d.grab_component_detected():
			state_parent.character_body_pick_up_manager_2d.attempt_grab()
		else: state_parent.attempt_interact()
	return ""

func exit() -> void:
	pass
