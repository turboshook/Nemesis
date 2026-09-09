extends FSMState

var _attack_time: float = 0.0

func enter() -> void:
	print("attacking ahh!!!")
	_attack_time = 0.0

func physics_process(delta: float) -> String:
	# wait for some action to resolve
	_attack_time += delta
	if _attack_time <= 1.0: return ""
	if state_parent.can_chase_player(): return "Chase"
	return "Idle"

func exit() -> void:
	_attack_time = 0.0



