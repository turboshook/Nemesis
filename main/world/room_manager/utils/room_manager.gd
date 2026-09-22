extends Node2D
class_name RoomManager

var _config: RoomConfig
var _room_data: Dictionary 
var _current_room: Room

signal current_room_changed(new_room: Room)

func _ready() -> void:
	_config = load("res://main/world/room_manager/room_config.tres")
	# check the config fields individually for discrepencies that would effect
	# system behavior at runtime
	
	if !FileAccess.file_exists("res://main/world/room_manager/data/room_data.json"):
		printerr("RoomManager @ _ready(): room_data.json file path is invalid.")
		return
	var file_access: FileAccess = FileAccess.open("res://main/world/room_manager/data/room_data.json", FileAccess.READ)
	var parsed_room_data: Dictionary = JSON.parse_string(file_access.get_as_text())
	file_access.close()
	
	# cannot figure out how to preserve types when parsing JSON with var_to_str() output
	# other than to do this manually :/
	_room_data["config"] = {
			"grid_unit_pixel_size": str_to_var(parsed_room_data.config.grid_unit_pixel_size),
			"player_collision_layer": int(parsed_room_data.config.player_collision_layer)
	}
	_room_data["rooms"] = {}
	for room_key: String in parsed_room_data.rooms.keys():
		_room_data.rooms[room_key] = {
			"scene_file_path": parsed_room_data.rooms[room_key].scene_file_path,
			"global_position": str_to_var(parsed_room_data.rooms[room_key].global_position),
			"rect": str_to_var(parsed_room_data.rooms[room_key].rect),
			"adjacent_rooms": parsed_room_data.rooms[room_key].adjacent_rooms
		}
	
	# need some Room scene to start with
	assert(get_child_count() != 0)
	
	for scene: Node in get_children(): 
		if not scene is Room: 
			scene.queue_free()
			continue
		if not _current_room:
			_current_room = scene
			continue
		scene.queue_free()
	
	_current_room.global_position = _room_data.rooms[_current_room.name].global_position
	_current_room.initialize()
	_current_room.player_entered.connect(_on_player_entered_room)
	_add_adjacent_rooms()
	current_room_changed.emit(_current_room)

func get_room_data() -> Dictionary:
	return _room_data

func get_current_room() -> Room:
	return _current_room

func free_all_rooms() -> void:
	# ensure the current room is properly exited before freeing
	if is_instance_valid(_current_room):
		_current_room.event_handler.handle_exit()
	for room: Room in get_children(): room.queue_free()

func _on_player_entered_room(new_room: Room) -> void:
	# sync with physics thread here to avoid cascading deferred calls downstream
	await get_tree().physics_frame 
	# new_room is current_room when RoomManager is first activated
	# _current_room is invalid when all rooms have been freed, likely to 
	# facilitate total world reinstantiation (player respawn, warp, etc.)
	if _current_room != new_room and is_instance_valid(_current_room):
		_current_room.event_handler.handle_exit()
	_current_room = new_room
	_current_room.event_handler.handle_enter()
	_add_adjacent_rooms()
	_free_distant_rooms()
	current_room_changed.emit(_current_room)

func _add_adjacent_rooms() -> void:
	var current_room_neighbors: Array = _room_data.rooms[_current_room.name].adjacent_rooms
	for adjacent_room_key: String in current_room_neighbors:
		var room_exists: bool = false
		for room: Room in get_children():
			if adjacent_room_key == room.name: 
				room_exists = true
				break
		if room_exists: continue
		instantiate_room(adjacent_room_key)

# NOTE: This return value only exists to facilitate the DevUtils 'goto' command
# REASON: presently can only add rooms via this function or Player detection, but
# _current_room is only updated via player collision. A higher-order object (like
# World) cannot immediately access _current_room after instantiating one. Maybe
# this is okay? idk
func instantiate_room(room_key: String) -> Room:
	if not _room_data.rooms.keys().has(room_key):
		printerr("RoomManager @ _instantiate_room(): Provided room key does not correspond to a key in room data.")
		return
	var new_room_data: Dictionary = _room_data.rooms[room_key]
	var new_room: Room = load(new_room_data.scene_file_path).instantiate()
	# order of operations matters here, move room BEFORE adding as child
	# prevents unintended behavior of the physics interpolators
	new_room.global_position = new_room_data.global_position
	add_child(new_room)
	new_room.initialize()
	new_room.player_entered.connect(_on_player_entered_room)
	return new_room

func _free_distant_rooms() -> void:
	var current_room_neighbors: Array = _room_data.rooms[_current_room.name].adjacent_rooms
	for room: Room in get_children():
		if room == _current_room: continue
		if room.name in current_room_neighbors: continue
		room.queue_free()
