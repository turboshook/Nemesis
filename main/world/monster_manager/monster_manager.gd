extends Node2D
class_name MonsterManager

@export var _player_reference: Player # TODO give to monster :)

@onready var nemesis_room_audio: AudioStreamPlayer = $NemesisRoomAudio
@onready var monster: CharacterBody2D = $Monster
@onready var monster_zone_container: Node2D = $MonsterZoneContainer

var _current_zone: MonsterZone
var _volume_tween: Tween

func _ready() -> void:
	
	for zone: MonsterZone in monster_zone_container.get_children():
		zone.player_entered.connect(_on_monster_zone_player_entered)
		zone.player_exited.connect(_on_monster_zone_player_exited)
	
	monster.global_position = Vector2.ZERO
	monster.player_reference = _player_reference
	monster.reset_physics_interpolation()
	monster.set_paused(true)

func _on_monster_zone_player_entered(entered_zone: MonsterZone) -> void:
	
	_current_zone = entered_zone
	_current_zone.collision_shape.shape.size += Vector2(12.0, 12.0)
	
	var zone_data: Dictionary = _current_zone.get_zone_data()
	
	var selected_position: Vector2
	if zone_data.init_positions.size() > 1:
		var valid_positions: Array[Vector2] = []
		valid_positions.resize(zone_data.init_positions.size() - 1)
		var nearest_position: Vector2
		var shortest_distance: float = INF
		for init_position: Vector2 in zone_data.init_positions:
			var distance: float = _player_reference.global_position.distance_to(init_position)
			if distance < shortest_distance:
				shortest_distance = distance
				nearest_position = init_position
		var valid_position_index: int = 0
		for init_position: Vector2 in zone_data.init_positions:
			if init_position == nearest_position: continue
			valid_positions[valid_position_index] = init_position
			valid_position_index += 1
		selected_position = valid_positions.pick_random()
	else: selected_position = zone_data.init_positions[0]
	
	# give zone-specific data to monster scene
	monster.set_patrol_positions(zone_data.patrol_positions)
	monster.zone_rect = zone_data.rect
	monster.detected_vibration_position = monster.NO_VIBRATION_POSITION
	monster.detected_vibration_priority = 0
	monster.global_position = selected_position
	monster.reset_physics_interpolation()
	monster.reset_ik()
	
	_start_audio_loop()
	
	if not monster.is_paused():
		monster.set_paused(true)
	
	await get_tree().physics_frame
	monster.set_paused(false)

@warning_ignore("unused_parameter")
func _on_monster_zone_player_exited(exited_zone: MonsterZone) -> void:
	
	exited_zone.collision_shape.shape.size -= Vector2(12.0, 12.0)
	
	# return if the Player is in another zone 
	for zone: MonsterZone in monster_zone_container.get_children():
		if zone.get_overlapping_bodies().size() > 0: 
			monster.finite_state_machine.change_state("Idle")
			return
	
	_current_zone = null
	
	monster.global_position = Vector2.ZERO
	monster.reset_physics_interpolation()
	monster.set_paused(true)
	
	_stop_audio_loop()

func _start_audio_loop() -> void:
	if is_instance_valid(_volume_tween): 
		if _volume_tween.is_running(): _volume_tween.kill()
	if not nemesis_room_audio.is_playing():
		nemesis_room_audio.volume_linear = 0.0
		nemesis_room_audio.play()
		monster.passive_loop.play()
	_volume_tween = create_tween()
	_volume_tween.tween_property(nemesis_room_audio, "volume_linear", 1.0, 2.0)

func _stop_audio_loop() -> void:
	if is_instance_valid(_volume_tween): 
		if _volume_tween.is_running(): _volume_tween.kill()
	_volume_tween = create_tween()
	await _volume_tween.tween_property(
		nemesis_room_audio, "volume_linear", 0.0, nemesis_room_audio.volume_linear/1.0
	).finished
	nemesis_room_audio.stop()
	monster.passive_loop.stop()
