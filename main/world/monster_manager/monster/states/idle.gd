extends FSMState

var _idle_time: float = 0.0

func enter() -> void:
	_idle_time = 0.0
	create_tween().tween_property(
		state_parent.eye_light, "scale", Vector2.ZERO, 0.5
	)
	state_parent.eye_sprite.self_modulate = state_parent.DEFAULT_COLOR
	state_parent.eye_light.color = state_parent.DEFAULT_COLOR

func physics_process(delta: float) -> String:
	_idle_time += delta
	if _idle_time >= 1.0: return "Patrol"
	if state_parent.detected_vibration_position != state_parent.NO_VIBRATION_POSITION: return "Investigate"
	#if state_parent.can_see_player(): return "Chase"
	# ^ there were issues with the Chase state persisting between zones where it wasn't supposed to
	# this doesn't appear to impact the balance of encounters very much
	return ""

func exit() -> void:
	_idle_time = 0.0

