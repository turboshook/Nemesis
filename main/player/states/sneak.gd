extends FSMState

func enter() -> void:
	var goofy_ahh_crouch: Tween = create_tween()
	goofy_ahh_crouch.tween_property(state_parent.sprite, "scale:y", 0.6, 0.1)

func physics_process(delta: float) -> String:
	state_parent.apply_move_friction(delta)
	state_parent.move_and_slide()
	if not state_parent.is_on_floor(): return "Airborne"
	return ""

func input(event: InputEvent) -> String:
	if event.is_action_released("input_down"): return "Idle"
	if event.is_action_pressed("action_0"):
		state_parent.attempt_ignore_platforms()
	return ""

func exit() -> void:
	var goofy_ahh_stand: Tween = create_tween()
	goofy_ahh_stand.tween_property(state_parent.sprite, "scale:y", 1.0, 0.1)



