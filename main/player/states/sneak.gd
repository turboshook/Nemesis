extends FSMState

var _prev_input: float = 0.0

func enter() -> void:
	state_parent.enable_sneak_collision(true)
	_prev_input = Input.get_axis("input_left", "input_right")
	if _prev_input != 0.0:
		state_parent.animations.play("Sneak")
		state_parent.sneak_loop_sound.play(
			randf_range(0.0, state_parent.sneak_loop_sound.stream.get_length())
		)

func physics_process(delta: float) -> String:
	if not Input.is_action_pressed("input_down") and state_parent.can_stand():
		return "Stand"
	var horizontal_input: float = Input.get_axis("input_left", "input_right")
	state_parent.horizontal_input = horizontal_input
	if horizontal_input != _prev_input:
		if horizontal_input == 0.0:
			state_parent.animations.play("Crouch", 0.05)
			state_parent.sneak_loop_sound.stop()
		else: 
			state_parent.animations.play("Sneak")
			state_parent.sneak_loop_sound.play(
				randf_range(0.0, state_parent.sneak_loop_sound.stream.get_length())
			)
	state_parent.update_body_face(state_parent.horizontal_input)
	state_parent.apply_move_acceleration(delta)
	state_parent.velocity *= 0.6
	state_parent.move_and_slide()
	_prev_input = horizontal_input
	if not state_parent.is_on_floor(): return "Airborne"
	return ""

func input(event: InputEvent) -> String:
	if event.is_action_pressed("action_0"):
		state_parent.attempt_ignore_platforms()
	return ""

func exit() -> void:
	state_parent.enable_sneak_collision(false)
	state_parent.sneak_loop_sound.stop()
