extends FSMState

# TODO

func enter() -> void:
	state_parent.chitter_loop.play(randf_range(0.0, state_parent.chitter_loop.stream.get_length()))
	state_parent.legs_loop.play(randf_range(0.0, state_parent.legs_loop.stream.get_length()))

func physics_process(_delta: float) -> String:
	return ""

func exit() -> void:
	state_parent.chitter_loop.stop()
	state_parent.legs_loop.stop()



