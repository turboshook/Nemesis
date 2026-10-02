extends FSMState

func enter() -> void:
	state_parent.animations.play("Idle")

func physics_process(delta: float) -> String:
	
	# do nothing if text viewer is active
	if is_instance_valid(state_parent.world_text_viewer):
		if state_parent.world_text_viewer.is_showing_text(): 
			state_parent.interactable_indicator.visible = false
			return ""
	
	state_parent.horizontal_input = sign(Input.get_axis("input_left", "input_right"))
	state_parent.apply_move_friction(delta)
	state_parent.move_and_slide()
	if state_parent.horizontal_input != 0.0: return "Move"
	if not state_parent.is_on_floor(): return "Airborne"
	return ""

func input(event: InputEvent) -> String:
	
	# do nothing if text viewer is active
	if is_instance_valid(state_parent.world_text_viewer):
		if state_parent.world_text_viewer.is_showing_text(): return ""
	
	if event.is_action_pressed("input_down"): return "Crouch"
	if event.is_action_pressed("input_up") and state_parent.can_climb(): return "Climb"
	if event.is_action_pressed("action_0"): return "Jump"
	if event.is_action_pressed("action_1"): 
		if state_parent.character_body_pick_up_manager_2d.is_body_picked_up():
			return "ChargeThrow"
		return "Interact"
	return ""

func exit() -> void:
	pass
