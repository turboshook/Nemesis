extends FSMState

func enter() -> void:
	pass

func physics_process(_delta: float) -> String:
	if not state_parent.is_paused(): return "Idle"
	return ""

func exit() -> void:
	pass



