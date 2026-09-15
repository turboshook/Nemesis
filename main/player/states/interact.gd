extends FSMState

var _interact_released: bool = false

func enter() -> void:
	state_parent.animations.play("Interact")
	_interact_released = false

func physics_process(delta: float) -> String:
	state_parent.apply_move_friction(delta)
	state_parent.move_and_slide()
	if state_parent.animations.is_playing(): return ""
	if state_parent.character_body_pick_up_manager_2d.grab_component_detected():
		state_parent.character_body_pick_up_manager_2d.attempt_grab()
	else: state_parent.attempt_interact()
	if state_parent.is_holding_interaction(): return "Interact/InteractHold"
	return "Interact/InteractRelease"

func exit() -> void:
	pass



