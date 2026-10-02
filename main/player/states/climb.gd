extends FSMState

var _prev_input: float 

func enter() -> void:
	create_tween().tween_property(
		state_parent,"global_position:x", state_parent.current_climb_surface.global_position.x, 0.1
	)
	_prev_input = 0.0
	state_parent.animations.play("ClimbStart")

func physics_process(_delta: float) -> String:
	
	# movement control #
	var climb_input: float = round(Input.get_axis("input_up", "input_down"))
	state_parent.set_velocity(
		Vector2(0.0, climb_input) * (Global.PlayerConstants.BASE_MOVE_SPEED * 0.5)
	)
	state_parent.move_and_slide()
	if state_parent.is_on_floor(): return "Idle"
	if not state_parent.can_climb(): return "Airborne"
	
	# animation control #
	if state_parent.animations.current_animation != "ClimbStart":
		if state_parent.animations.current_animation != "Climb" and !state_parent.animations.is_playing():
			state_parent.animations.play("Climb")
			state_parent.animations.set_speed_scale(0.0)
			state_parent.sneak_loop_sound.stop()
	else: return ""
	if climb_input != _prev_input and state_parent.animations.current_animation == "Climb":
		state_parent.animations.set_speed_scale(climb_input)
		if not state_parent.sneak_loop_sound.is_playing():
			state_parent.sneak_loop_sound.play()
	_prev_input = climb_input
	
	return ""

func input(event: InputEvent) -> String:
	if event.is_action_pressed("action_0"): return "Jump"
	return ""

func exit() -> void:
	state_parent.animations.set_speed_scale(1.0)
	state_parent.sneak_loop_sound.stop()
