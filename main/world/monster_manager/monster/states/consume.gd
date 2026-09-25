extends FSMState

func enter() -> void:
	_consume()

func physics_process(_delta: float) -> String:
	state_parent.grab_light_pivot.look_at(
		state_parent.player_reference.global_position + state_parent.PLAYER_BODY_CENTER_OFFSET
	)
	return ""

func exit() -> void:
	state_parent.z_index = 0
	create_tween().tween_property(
		state_parent.eye_light, "energy", 1.0, 1.0
	)
	state_parent.grab_light.energy = 1.0
	state_parent.grab_light.enabled = false

func _consume() -> void:
	create_tween().tween_property(
		state_parent, "global_position", state_parent.global_position - Vector2(0.0, 32.0), 0.5
	)
	await create_tween().tween_property(
		state_parent.player_reference, "global_position", state_parent.global_position + Vector2(0.0, 16.0), 1.0
	).set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_OUT).finished
	await get_tree().create_timer(0.5).timeout
	state_parent.z_index = 1
	create_tween().tween_property(
		state_parent, "global_position", state_parent.global_position + Vector2(0.0, 24.0), 1.5
	)

