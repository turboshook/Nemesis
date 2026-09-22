extends Node2D

const WORLD_DARKNESS_VALUES: Array[Color] = [
	Color("FFFFFF"),
	Color("7f7f7f"),
	Color("3f3f3f"),
	Color("000000")
]

@onready var screen_transition_manager: ScreenTransitionManager = $ScreenTransitionManager
@onready var world_darkness: CanvasModulate = $WorldDarkness
@onready var dust_particles: CPUParticles2D = $DustParticles
@onready var room_manager: RoomManager = $RoomManager
@onready var monster_manager: MonsterManager = $MonsterManager
@onready var world_camera: WorldCamera = $WorldCamera
@onready var player: Player = $Player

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
	screen_transition_manager.screen_fade_in(0.5)
