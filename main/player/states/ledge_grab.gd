extends FSMState

func enter() -> void:
	state_parent.velocity.y = 0.0
	var grabbed_ledge_offset: Vector2 = (
		state_parent.top_ledge_ray_cast.get_collision_point() - state_parent.top_ledge_ray_cast.global_position
	)
	create_tween().tween_property(
		state_parent, "global_position", state_parent.global_position + grabbed_ledge_offset, 0.1
	)
	state_parent.ledge_grab_sound.pitch_scale = randf_range(0.9, 1.0)
	state_parent.ledge_grab_sound.play()
	state_parent.animations.play("LedgeGrab")

func input(event: InputEvent) -> String:
	if event.is_action_pressed("action_0"): return "Jump"
	elif event.is_action_pressed("input_down"): return "Airborne"
	# TODO deal with regrabs in the below state change
	#elif event.is_action_pressed("input_down"): return "Airborne"
	return ""

func exit() -> void:
	state_parent.disable_ledge_detection(0.2)
