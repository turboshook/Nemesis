extends FSMState

var _attack_finished: bool = false
var _grabbed_player: bool = false

func enter() -> void:
	_attack_finished = false
	_grabbed_player = false
	_attack()

func physics_process(_delta: float) -> String:
	if not _attack_finished: return ""
	if _grabbed_player: return "Attack/Consume"
	#elif state_parent.global_position.distance_to(state_parent.player_reference.global_position) < 120.0: return "Chase" 
	elif state_parent.can_see_player(): return "Chase" 
	return "Idle"

func exit() -> void:
	if not _grabbed_player: state_parent.grab_light.enabled = false
	_attack_finished = false
	_grabbed_player = false

func _attack() -> void:
	
	await create_tween().tween_property(
		state_parent.eye_light, "energy", 5.0, 0.5
	).finished
	# prevents an attack from firing after the game end handling starts
	if not state_parent.is_physics_processing(): return 
	state_parent.chase_sting.play()
	var aim_position: Vector2 = state_parent.player_reference.global_position + state_parent.PLAYER_BODY_CENTER_OFFSET
	state_parent.grab_light_pivot.look_at(aim_position)
	state_parent.grab_light_pivot.reset_physics_interpolation()
	state_parent.grab_light.enabled = true
	state_parent.grab_light.energy = 5.0
	state_parent.grab_ray_cast.force_raycast_update()
	_grabbed_player = state_parent.grab_ray_cast.is_colliding()
	if not _grabbed_player:
		create_tween().tween_property(
			state_parent.eye_light, "energy", 1.0, 1.0
		)
		await create_tween().tween_property(
			state_parent.grab_light, "energy", 0.0, 1.0
		).finished
	else: 
		state_parent.player_reference.set_dead(true)
		await get_tree().create_timer(1.0).timeout
	_attack_finished = true

