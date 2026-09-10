extends FSMState

func enter() -> void:
	create_tween().tween_property(
		state_parent,"global_position:x", state_parent.current_climb_surface.global_position.x, 0.1
	)

func physics_process(_delta: float) -> String:
	var climb_input: float = Input.get_axis("input_up", "input_down")
	state_parent.set_velocity(
		Vector2(0.0, climb_input) * (Global.PlayerConstants.BASE_MOVE_SPEED * 0.5)
	)
	state_parent.move_and_slide()
	if not state_parent.can_climb(): return "Airborne"
	return ""

func input(event: InputEvent) -> String:
	if event.is_action_pressed("action_0"): return "Jump"
	#if event.is_action_pressed("input_left"): return "Idle"
	#if event.is_action_pressed("input_right"): return "Idle"
	return ""

func exit() -> void:
	pass
