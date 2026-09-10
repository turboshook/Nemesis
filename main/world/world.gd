extends Node2D

const WORLD_DARKNESS_VALUES: Array[Color] = [
	Color("FFFFFF"),
	Color("7f7f7f"),
	Color("3f3f3f"),
	Color("000000")
]

@onready var world_darkness: CanvasModulate = $WorldDarkness
@onready var dust_particles: CPUParticles2D = $DustParticles
@onready var room_manager: RoomManager = $RoomManager
@onready var world_camera: WorldCamera = $WorldCamera
@onready var player: Player = $Player

func _ready() -> void:
	var initial_room: Room = room_manager.get_current_room()
	
		# INIT PLAYER #
	player.global_position += initial_room.global_position
	#player.set_respawn_data(
		#room_manager.get_current_room(),
		#player.global_position,
		#player.body.scale.x
	#)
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

func _on_current_room_changed(new_room: Room) -> void:
	var room_pixel_rect: Rect2i = new_room.get_visible_pixel_rect() 
	world_camera.set_limits_from_pixel_rect(room_pixel_rect)
	dust_particles.global_position = room_pixel_rect.get_center() # obviously won't work for non 1x1 rooms
	#player.cache_room_reset_data()
	
	if new_room.world_handler_data:
		_handle_room_data(new_room.world_handler_data)

func _handle_room_data(room_data: WorldHandlerData) -> void:
	world_darkness.color = WORLD_DARKNESS_VALUES[room_data.light_level]
