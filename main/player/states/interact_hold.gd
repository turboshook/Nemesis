extends FSMState

func enter() -> void:
	state_parent.animations.play("InteractHold")

func physics_process(delta: float) -> String:
	state_parent.horizontal_input = Input.get_axis("input_left", "input_right")
	state_parent.apply_move_friction(delta)
	state_parent.move_and_slide()
	if state_parent.interactable_area_detection.get_overlapping_areas().size() == 0: return "Idle"
	return ""

func input(event: InputEvent) -> String:
	if event.is_action_released("action_1"): return "Idle"
	return ""

func exit() -> void:
	# accounts for edge case where the Player and holdable InteractableArea2D   
	# have become physically separated mid-interaction
	if is_instance_valid(state_parent.current_interactable):
		state_parent.current_interactable.stop_interact()



