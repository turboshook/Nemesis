extends FSMState

var _charge_time: float = 0.0

func enter() -> void:
	_charge_time = 0.0
	state_parent.throw_charge_meter_fill.scale.x = 0.0
	state_parent.throw_charge_display.visible = true

func physics_process(delta: float) -> String:
	state_parent.update_body_face(Input.get_axis("input_left", "input_right"))
	# could choose not to apply friction if there is some move input, idk for sure tho
	state_parent.apply_move_friction(delta)
	state_parent.apply_gravity(delta)
	state_parent.move_and_slide()
	_charge_time = min(_charge_time + delta, Global.PlayerConstants.MAX_THROW_CHARGE_TIME)
	state_parent.throw_charge_meter_fill.scale.x = _charge_time / Global.PlayerConstants.MAX_THROW_CHARGE_TIME
	return ""

func input(event: InputEvent) -> String:
	# can jump or crouch (sneak) to cancel this state
	if event.is_action_pressed("action_0") and state_parent.is_on_floor(): return "Jump"
	if event.is_action_released("action_1"):
		var throw: Vector2 = state_parent.get_aim_direction() * Global.PlayerConstants.MAX_THROW_FORCE * \
			(_charge_time / Global.PlayerConstants.MAX_THROW_CHARGE_TIME)
		state_parent.character_body_pick_up_manager_2d.attempt_release(throw)
		if state_parent.is_on_floor(): return "Idle"
		else: return "Airborne"
	return ""

func exit() -> void:
	_charge_time = 0.0
	state_parent.throw_charge_meter_fill.scale.x = 0.0
	state_parent.throw_charge_display.visible = false



