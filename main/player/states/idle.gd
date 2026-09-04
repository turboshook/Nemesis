extends FSMState

func enter() -> void:
	state_parent.velocity.y = 0.0

func physics_process(delta: float) -> String:
	state_parent.get_move_input()
	state_parent.apply_move_friction(delta)
	state_parent.move_and_slide()
	if state_parent.has_move_input(): return "Move"
	if not state_parent.is_on_floor(): return "Airborne"
	if state_parent.is_holding_interaction(): return "HoldInteraction"
	return ""

func input(event: InputEvent) -> String:
	if event.is_action_pressed("action_0"): return "Jump"
	elif event.is_action_pressed("action_1"): 
		if state_parent.character_body_pick_up_manager_2d.has_pick_up_component():
			if state_parent.character_body_pick_up_manager_2d.is_body_picked_up():
				var throw: Vector2 = (Vector2(4.0 * state_parent.body_pivot.scale.x, -2.0)).normalized() * 200.0
				state_parent.character_body_pick_up_manager_2d.attempt_release(throw)
			else: state_parent.character_body_pick_up_manager_2d.attempt_grab()
		else: state_parent.attempt_interact()
	return ""

func exit() -> void:
	pass
