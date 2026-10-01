extends FSMState

var _aim_direction: Vector2 = Vector2.ZERO
var _prev_aim_direction: Vector2 = Vector2.ZERO
var _throw_cancelled: bool = false

func enter() -> void:
	state_parent.back_arm_sprite.visible = true
	state_parent.back_arm_carry_sprite.visible = false
	state_parent.front_arm_sprite.visible = true
	state_parent.front_arm_carry_sprite.visible = false
	state_parent.throw_charge_time = 0.0
	state_parent.throw_charge_meter_fill.scale.x = 0.0
	state_parent.throw_charge_display.visible = true
	_aim_direction = Vector2.ZERO

func physics_process(delta: float) -> String:
	#state_parent.update_body_face(Input.get_axis("input_left", "input_right"))
	state_parent.update_body_face()
	state_parent.apply_move_friction(delta)
	state_parent.apply_gravity(delta)
	state_parent.move_and_slide()
	
	# charge
	state_parent.throw_charge_time = min(state_parent.throw_charge_time + delta, Global.PlayerConstants.MAX_THROW_CHARGE_TIME)
	state_parent.throw_charge_meter_fill.scale.x = state_parent.throw_charge_time / Global.PlayerConstants.MAX_THROW_CHARGE_TIME
	
	# aim animation controls
	_prev_aim_direction = _aim_direction
	_aim_direction = state_parent.get_aim_direction()
	if _aim_direction != _prev_aim_direction:
		if _aim_direction.x == 0.0:
			state_parent.animations.play("ChargeThrowUp")
		else: state_parent.animations.play("ChargeThrowForward")
	
	return ""

func input(event: InputEvent) -> String:
	# can jump or crouch (sneak) to cancel this state
	if event.is_action_pressed("action_0") and state_parent.is_on_floor(): 
		_throw_cancelled = true
		return "Jump"
	if event.is_action_released("action_1"): return "ChargeThrow/ChargeThrowRelease"
	if event.is_action_pressed("input_down"):
		_throw_cancelled = true
		if state_parent.is_on_floor(): return "Idle"
		else: return "Airborne"
	return ""

func exit() -> void:
	state_parent.throw_charge_meter_fill.scale.x = 0.0
	state_parent.throw_charge_display.visible = false
	if _throw_cancelled:
		state_parent.back_arm_sprite.visible = false
		state_parent.back_arm_carry_sprite.visible = true
		state_parent.front_arm_sprite.visible = false
		state_parent.front_arm_carry_sprite.visible = true
	_throw_cancelled = false


