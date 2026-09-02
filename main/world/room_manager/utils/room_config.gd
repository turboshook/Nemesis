extends Resource
class_name RoomConfig 
# this should be named xConfig where x is the name of whatever this is

@export_category("World")
@export var grid_unit_pixel_size: Vector2i = Vector2i(320, 184)
@export_range(0, 32) var player_collision_layer: int = 0
@export_category("Scene")
@export var screen_guide_texture: CompressedTexture2D
@export var background_grid_texture: CompressedTexture2D
