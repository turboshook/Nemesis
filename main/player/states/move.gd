extends FSMState

func enter() -> void:
	pass

func physics_process(delta: float) -> String:
	state_parent.get_move_input()
	state_parent.update_body_face()
	state_parent.apply_move_acceleration(delta)
	state_parent.move_and_slide()
	if not state_parent.has_move_input(): return "Idle"
	if not state_parent.is_on_floor(): return "Airborne"
	if state_parent.is_holding_interaction(): return "HoldInteraction"
	return ""

func input(event: InputEvent) -> String:
	if event.is_action_pressed("action_0"): return "Jump"
	elif event.is_action_pressed("action_1"): 
		if state_parent.character_body_pick_up_manager_2d.has_pick_up_component():
			if state_parent.character_body_pick_up_manager_2d.is_body_picked_up():
				var throw: Vector2 = state_parent.get_aim_direction() * Global.PlayerConstants.MAX_THROW_FORCE
				state_parent.character_body_pick_up_manager_2d.attempt_release(throw)
			else: state_parent.character_body_pick_up_manager_2d.attempt_grab()
		else: state_parent.attempt_interact()
	return ""

func exit() -> void:
	pass
