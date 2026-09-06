@tool
extends Node
class_name RoomDataBuilder

@warning_ignore("unused_private_class_variable")
@export_tool_button("Build Room Data", ) var _build_room_data_button: Callable = _build_room_data

func _build_room_data() -> void:
	var module_path: String = scene_file_path.get_base_dir()
	var config: RoomConfig = load(str(module_path, "/room_config.tres"))
	var all_data: Dictionary = {
		"config": {
			"grid_unit_pixel_size": var_to_str(config.grid_unit_pixel_size),
			"player_collision_layer": config.player_collision_layer
		},
		"rooms":{}
	}
	print("RoomDataBuilder @ _build_room_data: Configuration loaded.")
	
	# initialization pass
	for node: Node in get_children():
		if node.name == "Utils": continue
		var room: Room = node
		@warning_ignore("integer_division")
		var room_dictionary: Dictionary = {
			"scene_file_path": room.get_scene_file_path(),
			"global_position": var_to_str(room.global_position),
			"rect": var_to_str(
				Rect2i(
					room.global_position as Vector2i / config.grid_unit_pixel_size,
					room.grid_size
				)
			),
			"adjacent_rooms": []
		}
		all_data.rooms[room.name] = room_dictionary
	print("RoomDataBuilder @ _build_room_data: Initialized room data.")
	
	# rect-based room adjacency pass
	for room_key: String in all_data.rooms.keys():
		var current_room_data: Dictionary = all_data.rooms[room_key]
		var current_rect: Rect2i = str_to_var(current_room_data.rect)
		
		# for every x coordinate in the room's rect
		for x_coordinate: int in range(current_rect.position.x, current_rect.position.x + current_rect.size.x):
			
			# for every y coordinate in the room's rect
			for y_coordinate: int in range(current_rect.position.y, current_rect.position.y + current_rect.size.y):
				
				# test points in all cardinal directions from the current rect point
				var test_points: Array[Vector2] = [
					Vector2i(x_coordinate + 1, y_coordinate),
					Vector2i(x_coordinate - 1, y_coordinate),
					Vector2i(x_coordinate, y_coordinate + 1),
					Vector2i(x_coordinate, y_coordinate - 1),
				]
				
				for test_point: Vector2i in test_points:
					for other_key: String in all_data.rooms.keys():
						if other_key == room_key: continue
						var other_rect: Rect2i = str_to_var(all_data.rooms[other_key].rect)
						if not other_rect.has_point(test_point): continue
						# if the test point is within the other rect, it is adjacent to current room
						all_data.rooms[room_key].adjacent_rooms.append(other_key)
	print("RoomDataBuilder @ _build_room_data: Adjacent rooms found.")
	
	var file_path: String = str(module_path, "/data/room_data.json")
	var dump: FileAccess = FileAccess.open(file_path, FileAccess.WRITE)
	var string_data: String = JSON.stringify(all_data, "\t", false)
	dump.store_line(string_data)
	dump.close()
	print("RoomDataBuilder @ _build_room_data: All data written to ", file_path, ".")
	print()
	
