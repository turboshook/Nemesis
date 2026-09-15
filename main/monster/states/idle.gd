extends FSMState

var _idle_time: float = 0.0

func enter() -> void:
	_idle_time = 0.0
	state_parent.eye_sprite.self_modulate = state_parent.DEFAULT_COLOR
	state_parent.eye_light.color = state_parent.DEFAULT_COLOR

func physics_process(delta: float) -> String:
	_idle_time += delta
	if _idle_time >= 1.0: return "Patrol"
	if state_parent.detected_vibration_position != state_parent.NO_VIBRATION_POSITION: return "Investigate"
	if state_parent.chase_player_detector.can_see_player(): return "Chase"
	return ""

func exit() -> void:
	_idle_time = 0.0

