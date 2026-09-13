extends Node2D
class_name MonsterManager

@export var _player_reference: Player # TODO give to monster :)

@onready var nemesis_room_audio: AudioStreamPlayer = $NemesisRoomAudio
@onready var monster: CharacterBody2D = $Monster

@onready var zone_0: Area2D = $Zone0
@onready var zone_0_initialization_markers: Array[MonsterInitializationMarker] = [
	$Zone0/MonsterInitializationMarker, 
	$Zone0/MonsterInitializationMarker2, 
	$Zone0/MonsterInitializationMarker3, 
	$Zone0/MonsterInitializationMarker4
]
@onready var zone_1: Area2D = $Zone1
@onready var zone_1_initialization_markers: Array[MonsterInitializationMarker] = [
	$Zone1/MonsterInitializationMarker
]

func _ready() -> void:
	# TODO - don't keep this pattern
	zone_0.body_entered.connect(_on_zone_0_body_entered)
	zone_0.body_exited.connect(_on_zone_0_body_exited)
	zone_1.body_entered.connect(_on_zone_1_body_entered)
	zone_1.body_exited.connect(_on_zone_1_body_exited)
	
	monster.global_position = Vector2.ZERO
	monster.reset_physics_interpolation()
	monster.set_paused(true)

func _start_audio_loop() -> void:
	nemesis_room_audio.volume_linear = 0.0
	nemesis_room_audio.play()
	create_tween().tween_property(nemesis_room_audio, "volume_linear", 1.0, 2.0)
	monster.passive_loop.play()

func _stop_audio_loop() -> void:
	await create_tween().tween_property(
		nemesis_room_audio, "volume_linear", 0.0, nemesis_room_audio.volume_linear/1.0
	).finished
	nemesis_room_audio.stop()
	monster.passive_loop.stop()

func _handle_zone_entered(initialization_markers: Array[MonsterInitializationMarker]) -> void:
	
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	
	var patrol_positions: Array[Vector2] = []
	var selected_marker: MonsterInitializationMarker
	
	# TOOD the on screen visibility thing isn't working, just decide the selected
	# marker based on pure proximity to the player if there's more than one marker
	for marker: MonsterInitializationMarker in initialization_markers:
		patrol_positions.append(marker.global_position) # get these a different way
		if marker.can_initialize_monster() or initialization_markers.size() == 1:
			selected_marker = marker
	
	monster.global_position = selected_marker.global_position
	monster.patrol_positions = patrol_positions
	monster.reset_physics_interpolation()
	monster.set_paused(false)
	# pass other data or something
	
	_start_audio_loop()

func _handle_zone_exited() -> void:
	monster.global_position = Vector2.ZERO
	monster.reset_physics_interpolation()
	monster.set_paused(true)
	
	_stop_audio_loop()

func _on_zone_0_body_entered(_body: Node2D) -> void:
	zone_0_initialization_markers.shuffle()
	_handle_zone_entered(zone_0_initialization_markers)

func _on_zone_0_body_exited(_body: Node2D) -> void:
	_handle_zone_exited()

func _on_zone_1_body_entered(_body: Node2D) -> void:
	zone_1_initialization_markers.shuffle()
	_handle_zone_entered(zone_1_initialization_markers)

func _on_zone_1_body_exited(_body: Node2D) -> void:
	_handle_zone_exited()
