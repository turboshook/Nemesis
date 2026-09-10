extends FSMState

func enter() -> void:
	state_parent.velocity.y = 0.0

func input(event: InputEvent) -> String:
	if event.is_action_pressed("action_0"): return "Jump"
	elif event.is_action_pressed("input_down"): return "Airborne"
	# TODO deal with regrabs in the below state change
	#elif event.is_action_pressed("input_down"): return "Airborne"
	return ""

func exit() -> void:
	state_parent.disable_ledge_detection(0.2)
