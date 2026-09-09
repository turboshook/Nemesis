extends FSMState

var _idle_time: float = 0.0

func enter() -> void:
	_idle_time = 0.0

func physics_process(delta: float) -> String:
	_idle_time += delta
	if _idle_time >= 1.0: return "Patrol"
	if state_parent.can_chase_player(): return "Chase"
	return ""

func exit() -> void:
	_idle_time = 0.0



