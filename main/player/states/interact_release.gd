extends FSMState

func enter() -> void:
	state_parent.animations.play("InteractRelease")
	if state_parent.character_body_pick_up_manager_2d.is_body_picked_up():
		state_parent.back_arm_sprite.visible = false
		state_parent.back_arm_carry_sprite.visible = true
		state_parent.front_arm_sprite.visible = false
		state_parent.front_arm_carry_sprite.visible = true

func physics_process(delta: float) -> String:
	state_parent.apply_move_friction(delta)
	state_parent.move_and_slide()
	if state_parent.animations.is_playing(): return ""
	return "Idle"

func exit() -> void:
	pass



