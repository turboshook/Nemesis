extends FSMState

var _watch_time: float = 0.0

func enter() -> void:
	_watch_time = 0.0

func physics_process(delta: float) -> String:
	_watch_time += delta
	if _watch_time >= 3.0: return "Patrol"
	elif state_parent.can_attack_player(): return "Attack"
	elif state_parent.can_chase_player(): return "Chase"
	return ""

func exit() -> void:
	_watch_time = 0.0



