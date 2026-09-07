extends FSMState

func enter() -> void:
	state_parent.enable_sneak_collision(true)
	
	var goofy_ahh_crouch: Tween = create_tween()
	goofy_ahh_crouch.tween_property(state_parent.sprite, "scale:y", 0.6, 0.1)
	# await crouch animation finished somewhere

func physics_process(delta: float) -> String:
	if not Input.is_action_pressed("input_down") and state_parent.can_stand():
		return "Idle"
	state_parent.horizontal_input = Input.get_axis("input_left", "input_right")
	state_parent.update_body_face(state_parent.horizontal_input)
	state_parent.apply_move_acceleration(delta)
	state_parent.velocity *= 0.75
	state_parent.move_and_slide()
	if not state_parent.is_on_floor(): return "Airborne"
	return ""

func input(event: InputEvent) -> String:
	#if event.is_action_released("input_down"): return "Idle"
	if event.is_action_pressed("action_0"):
		state_parent.attempt_ignore_platforms()
	return ""

func exit() -> void:
	state_parent.enable_sneak_collision(false)
	
	var goofy_ahh_stand: Tween = create_tween()
	goofy_ahh_stand.tween_property(state_parent.sprite, "scale:y", 1.0, 0.1)
	# await stand animation finished somewhere
