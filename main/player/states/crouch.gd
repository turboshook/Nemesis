extends FSMState

var _crouch_finished: bool = false

func enter() -> void:
	_crouch_finished = false
	state_parent.animations.play("Crouch")
	await state_parent.animations.animation_finished
	_crouch_finished = true

func physics_process(_delta: float) -> String:
	if not _crouch_finished: return ""
	if state_parent.character_body_pick_up_manager_2d.is_body_picked_up(): return ""
	return "Sneak"

func input(event: InputEvent) -> String:
	if event.is_action_pressed("action_0"):
		state_parent.attempt_ignore_platforms()
	if event.is_action_released("input_down"): return "Stand"
	return ""
