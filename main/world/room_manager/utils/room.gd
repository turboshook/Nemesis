@tool
extends Node2D
class_name Room

var utils: Node2D
var environment: Node2D
var entities: Node2D
var instance_container: Node2D
var _room_guide: Control

@export var grid_size: Vector2i = Vector2i(1, 1):
	set(new_value):
		grid_size = new_value
		if Engine.is_editor_hint(): _update_template_guide()
@export var world_handler_data: WorldHandlerData
var _event_handler_key: String = "" # TODO refactor this to just drag a script in? # un exporting until I have a use case
@export_group("Visibility Padding")
@export var _top_padding: int = 0
@export var _left_padding: int = 0
@export var _right_padding: int = 0
@export var _bottom_padding: int = 4

var _player_detector: Area2D
var _config: RoomConfig
var event_handler: RoomEventHandler

signal player_entered(self_reference: Room)

# Create all utility child scenes
func _ready() -> void:
	
	# TODO warnings if this room cannot find the room config file
	_config = load("res://main/world/room_manager/room_config.tres")
	
	if Engine.is_editor_hint() and get_tree().edited_scene_root == self and get_child_count() == 0:
		
		print("New room! Creating child util scenes.")
		
		var room_guide_scene: Control = Control.new()
		add_child(room_guide_scene)
		room_guide_scene.owner = self
		room_guide_scene.name = "RoomGuide"
		room_guide_scene.set_meta("_edit_lock_", true)
		room_guide_scene.custom_minimum_size = _config.grid_unit_pixel_size
		room_guide_scene.z_index = -10
		var background_grid: TextureRect = TextureRect.new()
		room_guide_scene.add_child(background_grid)
		background_grid.owner = self
		background_grid.name = "BackgroundGrid"
		background_grid.set_meta("_edit_lock_", true)
		background_grid.texture = _config.background_grid_texture
		background_grid.stretch_mode = TextureRect.STRETCH_TILE
		background_grid.set_anchors_preset(Control.PRESET_FULL_RECT)
		var screen_grid: TextureRect = TextureRect.new()
		room_guide_scene.add_child(screen_grid)
		screen_grid.owner = self
		screen_grid.name = "ScreenGrid"
		screen_grid.set_meta("_edit_lock_", true)
		screen_grid.texture = _config.screen_guide_texture
		screen_grid.stretch_mode = TextureRect.STRETCH_TILE
		screen_grid.set_anchors_preset(Control.PRESET_FULL_RECT)
		
		var utils_scene: Node2D = Node2D.new()
		add_child(utils_scene)
		utils_scene.owner = self
		utils_scene.name = "Utils"
		utils_scene.set_meta("_edit_lock_", true)
		
		var environment_scene: Node2D = Node2D.new()
		add_child(environment_scene)
		environment_scene.owner = self
		environment_scene.name = "Environment"
		environment_scene.set_meta("_edit_lock_", true)
		
		var entities_scene: Node2D = Node2D.new()
		add_child(entities_scene)
		entities_scene.owner = self
		entities_scene.name = "Entities"
		entities_scene.set_meta("_edit_lock_", true)
		
		var instance_container_scene: Node2D = Node2D.new()
		add_child(instance_container_scene)
		instance_container_scene.owner = self
		instance_container_scene.name = "InstanceContainer"
		instance_container_scene.set_meta("_edit_lock_", true)
	
	#if not Engine.is_editor_hint(): _room_guide.queue_free()
	else: _update_template_guide()
	
	# store nodes in these variables regardless of whether they were just created
	_room_guide = get_node("RoomGuide")
	utils = get_node("Utils")
	environment = get_node("Environment")
	entities = get_node("Entities")
	instance_container = get_node("InstanceContainer")
	
	if not Engine.is_editor_hint(): _room_guide.z_index = -10

func _update_template_guide() -> void:
	# dumb errors being thrown when editing, this check makes them go away
	if not is_instance_valid(_room_guide): return
	_room_guide.size.x = grid_size.x * _config.grid_unit_pixel_size.x
	_room_guide.size.y = grid_size.y * _config.grid_unit_pixel_size.y

# TODO address redundant write to _config
func initialize() -> void:
	_player_detector = Area2D.new()
	# direct node reference because newly-added Rooms will not be ready yet
	utils.add_child(_player_detector)
	var collision_shape: CollisionShape2D = CollisionShape2D.new()
	_player_detector.add_child(collision_shape)
	var room_pixel_size: = Vector2(grid_size * _config.grid_unit_pixel_size)
	collision_shape.position = room_pixel_size/2.0
	var collision_rectangle: RectangleShape2D = RectangleShape2D.new()
	collision_rectangle.size = Vector2(
		room_pixel_size.x - 16.0,
		room_pixel_size.y - 24.0
	)
	collision_shape.shape = collision_rectangle
	_player_detector.set_collision_layer_value(1, false)
	_player_detector.set_collision_mask_value(1, false)
	_player_detector.set_collision_mask_value(_config.player_collision_layer, true)
	_player_detector.body_entered.connect(_on_body_entered)
	collision_shape.visible = false
	
	event_handler = RoomEventHandler.new()
	# TODO validate key
	if _event_handler_key != "":
		var script_path: String = str(
			"res://game/world/room_manager/room_event_handlers/",
			_event_handler_key, ".gd"
		)
		event_handler.set_script(load(script_path))
	event_handler.initialize(self)

func get_visible_pixel_rect() -> Rect2i:
	var visible_pixel_rect: Rect2i = Rect2i(
		global_position as Vector2i,
		grid_size * _config.grid_unit_pixel_size
	)
	visible_pixel_rect.position.y += _top_padding
	visible_pixel_rect.position.x += _left_padding
	visible_pixel_rect.end.x -= _right_padding
	visible_pixel_rect.end.y -= _bottom_padding
	return visible_pixel_rect

func get_instance_container() -> Node2D:
	return instance_container

func _on_body_entered(body: Node2D) -> void:
	if not "Player" in body.name: return # eh
	player_entered.emit(self)
