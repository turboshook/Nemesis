extends Node2D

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
	world_camera.set_follow_target(player.sprite)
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
	#player.cache_room_reset_data()
	
