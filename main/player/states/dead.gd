extends FSMState

func enter() -> void:
	state_parent.set_collision_mask_value(1, false)
	state_parent.animations.play("Grabbed")
	if is_instance_valid(state_parent.current_interactable):
		state_parent.current_interactable.stop_interact()
	state_parent.character_body_pick_up_manager_2d.attempt_release(Vector2.ZERO)
	state_parent.back_arm_sprite.visible = true
	state_parent.back_arm_carry_sprite.visible = false
	state_parent.front_arm_sprite.visible = true
	state_parent.front_arm_carry_sprite.visible = false
	state_parent.died.emit()

func physics_process(_delta: float) -> String:
	return ""

func exit() -> void:
	state_parent.set_collision_mask_value(1, true)



