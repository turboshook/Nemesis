extends FSMState

func enter() -> void:
	pass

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

@warning_ignore("unused_parameter")
func input(event: InputEvent) -> String:
	return ""

func exit() -> void:
	pass
