extends FSMState

var _hard_land_finished: bool = false

func enter() -> void:
	SignalBus.vibration_created.emit(state_parent.global_position, 1)
	_hard_land_finished = false
	state_parent.animations.play("HardLand")
	await state_parent.animations.animation_finished
	_hard_land_finished = true

func physics_process(_delta: float) -> String:
	if not _hard_land_finished: return ""
	return "Idle"

