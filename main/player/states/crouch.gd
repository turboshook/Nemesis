extends FSMState

var _crouch_finished: bool = false

func enter() -> void:
	_crouch_finished = false
	state_parent.animations.play("Crouch")
	await state_parent.animations.animation_finished
	_crouch_finished = true

func physics_process(_delta: float) -> String:
	if not _crouch_finished: return ""
	return "Sneak"

