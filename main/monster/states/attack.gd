extends FSMState

var _attack_time: float = 0.0

func enter() -> void:
	_attack_time = 0.0

func physics_process(delta: float) -> String:
	# wait for some action to resolve
	_attack_time += delta
	if _attack_time <= 1.0: return ""
	if state_parent.global_position.distance_to(state_parent.player_reference.global_position) < 120.0: return "Chase" 
	return "Idle"

func exit() -> void:
	_attack_time = 0.0



