extends FSMState

var _aim_direction: Vector2 = Vector2.ZERO
var _buffer_time: float = 0.0

func enter() -> void:
	_aim_direction = state_parent.get_aim_direction()
	if _aim_direction.x == 0.0:
		state_parent.animations.play("ThrowUp")
	else: state_parent.animations.play("ThrowForward")
	state_parent.throw_sound.play()

func physics_process(delta: float) -> String:
	state_parent.apply_move_friction(delta)
	state_parent.apply_gravity(delta)
	state_parent.move_and_slide()
	if state_parent.character_body_pick_up_manager_2d.is_body_picked_up():
		var throw: Vector2 = _aim_direction * Global.PlayerConstants.MAX_THROW_FORCE * \
			(state_parent.throw_charge_time / Global.PlayerConstants.MAX_THROW_CHARGE_TIME)
		state_parent.character_body_pick_up_manager_2d.attempt_release(throw)
	if state_parent.animations.is_playing(): return ""
	if not state_parent.is_on_floor(): return "Airborne"
	return "Idle"

func exit() -> void:
	state_parent.throw_charge_time = 0.0
	_buffer_time = 0.0



