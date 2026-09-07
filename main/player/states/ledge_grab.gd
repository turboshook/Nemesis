extends FSMState

func enter() -> void:
	pass

func input(event: InputEvent) -> String:
	if event.is_action_pressed("action_0"): return "Jump"
	# TODO deal with regrabs in the below state change
	#elif event.is_action_pressed("input_down"): return "Airborne"
	return ""

func exit() -> void:
	pass



