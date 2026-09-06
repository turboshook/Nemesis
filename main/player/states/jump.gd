extends FSMState

func enter() -> void:
	state_parent.velocity.y = Global.PlayerConstants.JUMP_VELOCITY
	# TODO play jump sound here

func physics_process(delta: float) -> String:
	state_parent.get_move_input()
	state_parent.update_body_face()
	if state_parent.has_move_input():
		state_parent.apply_move_acceleration(delta)
	else: state_parent.apply_move_friction(delta)
	state_parent.apply_gravity(delta)
	state_parent.move_and_slide()
	if state_parent.is_on_ceiling(): state_parent.velocity.y = 0.0
	if state_parent.is_on_floor(): 
		# TODO play landing sound here
		return "Idle"
	return ""

func input(event: InputEvent) -> String:
	if event.is_action_released("action_0"): return "Airborne"
	elif event.is_action_pressed("action_1"): 
		if state_parent.character_body_pick_up_manager_2d.has_pick_up_component():
			if state_parent.character_body_pick_up_manager_2d.is_body_picked_up():
				var throw: Vector2 = state_parent.get_aim_direction() * Global.PlayerConstants.MAX_THROW_FORCE
				state_parent.character_body_pick_up_manager_2d.attempt_release(throw)
			else: state_parent.character_body_pick_up_manager_2d.attempt_grab()
		else: state_parent.attempt_interact()
	return ""

func exit() -> void:
	if state_parent.velocity.y <= Global.PlayerConstants.SHORT_HOP_VELOCITY:
		state_parent.velocity.y = Global.PlayerConstants.SHORT_HOP_VELOCITY
