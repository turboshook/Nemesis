extends Node2D

const WORLD_DARKNESS_VALUES: Array[Color] = [
	Color("FFFFFF"),
	Color("7f7f7f"),
	Color("3f3f3f"),
	Color("000000")
]

@onready var screen_transition_manager: ScreenTransitionManager = $ScreenTransitionManager
@onready var game_end_screen: Control = $ScreenTransitionManager/GameEndScreen
@onready var world_text_viewer: WorldTextViewer = $ScreenTransitionManager/WorldTextViewer
@onready var world_darkness: CanvasModulate = $WorldDarkness
@onready var dust_particles: CPUParticles2D = $DustParticles
@onready var room_manager: RoomManager = $RoomManager
@onready var monster_manager: MonsterManager = $MonsterManager
@onready var player: Player = $Player
@onready var world_camera: WorldCamera = $WorldCamera
@onready var game_end_player_detector: PlayerDetector2D = $GameEndPlayerDetector

var _player_respawn_data: Dictionary = {
}

func _ready() -> void:
	var initial_room: Room = room_manager.get_current_room()
	
		# INIT PLAYER #
	player.global_position += initial_room.global_position
	_on_player_reached_checkpoint(
		room_manager.get_current_room().name,
		player.global_position,
		player.body.scale.x
	)
	player.died.connect(_on_player_died)
	#var callbacks: Dictionary = {
		#"get_current_instance_container": get_current_instance_container
	#}
	#player.callbacks = callbacks
	
		# INIT WORLD CAMERA
	var room_pixel_rect: Rect2i = initial_room.get_visible_pixel_rect() 
	world_camera.set_limits_from_pixel_rect(room_pixel_rect)
	
		# INIT HUD #
	#player_health_display.initialize(player.health_component)
	#player_treasure_display.initialize(player.treasure_manager)
	
		# SIGNALS #
	room_manager.current_room_changed.connect(_on_current_room_changed)
	SignalBus.player_reached_checkpoint.connect(_on_player_reached_checkpoint)
	game_end_player_detector.body_entered.connect(_on_game_end_player_detector_body_entered)
	
	AudioManager.play_bgm(0.0)
	
	DevUtils.init_command("darkness", _dev_utils_darkness, [DevUtils.ArgTypes.INT])
	DevUtils.init_command("rooms", _dev_utils_get_room_keys)
	DevUtils.init_command("currentroom", func(): return room_manager.get_current_room().name)
	DevUtils.init_command("goto", _dev_utils_goto, [DevUtils.ArgTypes.STRING])

func _on_current_room_changed(new_room: Room) -> void:
	var room_pixel_rect: Rect2i = new_room.get_visible_pixel_rect() 
	world_camera.set_limits_from_pixel_rect(room_pixel_rect)
	dust_particles.global_position = room_pixel_rect.get_center() # obviously won't work for non 1x1 rooms
	#player.cache_room_reset_data()
	
	if new_room.world_handler_data:
		_handle_room_data(new_room.world_handler_data)

func _on_player_reached_checkpoint(room_key: String, respawn_position: Vector2, body_scale_x: float) -> void:
	_player_respawn_data = {
		"room_key": room_key,
		"global_position": respawn_position,
		"body_scale_x": body_scale_x
	}

func _handle_room_data(room_data: WorldHandlerData) -> void:
	world_darkness.color = WORLD_DARKNESS_VALUES[room_data.light_level]

func _on_player_died() -> void:
	await get_tree().create_timer(3.5).timeout
	await screen_transition_manager.screen_fade_out(0.5).finished
	monster_manager.monster.set_paused(true)
	room_manager.free_all_rooms()
	await get_tree().physics_frame
	room_manager.instantiate_room(_player_respawn_data.room_key)
	player.global_position = _player_respawn_data.global_position
	player.body.scale.x = _player_respawn_data.body_scale_x
	player.reset_physics_interpolation()
	player.set_dead(false)
	await get_tree().create_timer(1.0).timeout
	screen_transition_manager.screen_fade_in(0.5)

func _on_game_end_player_detector_body_entered(_body: Node2D) -> void:
	AudioManager.stop_bgm(0.0)
	player.set_physics_process(false)
	monster_manager.monster.set_process(false)
	monster_manager.monster.set_physics_process(false)
	monster_manager.monster.continuous_animations.stop()
	monster_manager.monster.passive_loop.stop()
	monster_manager.monster.chitter_loop.stop()
	monster_manager.monster.legs_loop.stop()
	await game_end_screen.play_animation()
	await screen_transition_manager.screen_fade_out(3.0).finished
	await create_tween().tween_property(
		monster_manager.nemesis_room_audio, "volume_linear", 0.0, 1.0
	).finished
	monster_manager.nemesis_room_audio.stop()
	#get_tree().reload_current_scene()

func _dev_utils_darkness(level: int) -> void:
	level = clamp(level, 0, WORLD_DARKNESS_VALUES.size() - 1)
	world_darkness.color = WORLD_DARKNESS_VALUES[level]

func _dev_utils_get_room_keys() -> String:
	var return_string: String = ""
	for key: String in room_manager.get_room_data().rooms.keys():
		return_string += str("\n", key)
	return return_string

func _dev_utils_goto(target_room_key: String) -> String:
	if room_manager.get_current_room().name == target_room_key:
		return str(target_room_key, " is current room.")
	var room_data: Dictionary = room_manager.get_room_data()
	if not room_data.rooms.has(target_room_key): 
		return str("Invalid room key ", target_room_key)
	var new_room: Room = room_manager.get_node_or_null(target_room_key)
	if not new_room: 
		new_room = room_manager.instantiate_room(target_room_key)
	var go_to_global_position: Vector2 = Vector2.ZERO
	var return_string: String = str("Going to ", target_room_key)
	var go_to_marker: Marker2D = new_room.utils.get_node_or_null("GoToMarker")
	if not go_to_marker:
		var room_rect: Rect2 = new_room.get_visible_pixel_rect()
		go_to_global_position = Vector2(
			room_rect.position.x + (room_rect.size.x / 2.0),
			room_rect.position.y + (room_rect.size.y / 2.0)
		)
		return_string += str("\nNo GoToMarker found under ", target_room_key, " Utils node, moving Player to room geometric center.")
	else: go_to_global_position = go_to_marker.global_position
	player.global_position = go_to_global_position
	player.reset_physics_interpolation()
	return return_string
