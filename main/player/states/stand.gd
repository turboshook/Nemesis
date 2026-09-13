extends FSMState

var _stand_finished: bool = false

func enter() -> void:
	_stand_finished = false
	state_parent.animations.play("Stand")
	await state_parent.animations.animation_finished
	_stand_finished = true

func physics_process(_delta: float) -> String:
	if not _stand_finished: return ""
	return "Idle"

