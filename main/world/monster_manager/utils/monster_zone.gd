@tool
extends Area2D
class_name MonsterZone

@export_category("Dependencies")
@export var collision_shape: CollisionShape2D
@export var navigation_region: NavigationRegion2D
@export var init_markers_container: Node2D
@export var patrol_markers_container: Node2D

var _zone_data: Dictionary

signal player_entered(self_reference: MonsterZone)
signal player_exited(self_reference: MonsterZone)

func _init() -> void:
	set_collision_layer_value(1, false)
	set_collision_mask_value(2, true)
	set_collision_mask_value(1, false)

func _ready() -> void:
	if Engine.is_editor_hint(): return
	if collision_shape:
		var local_rect: Rect2 = collision_shape.shape.get_rect()
		_zone_data["rect"] = Rect2(
			collision_shape.global_position + local_rect.position,
			local_rect.size
		)
	if init_markers_container:
		var init_positions: Array[Vector2] = []
		init_positions.resize(init_markers_container.get_child_count())
		var i: int = 0
		for marker: Marker2D in init_markers_container.get_children():
			init_positions[i] = marker.global_position
			i += 1
		_zone_data["init_positions"] = init_positions
	if patrol_markers_container:
		var patrol_positions: Array[Vector2] = []
		patrol_positions.resize(patrol_markers_container.get_child_count())
		var i: int = 0
		for marker: Marker2D in patrol_markers_container.get_children():
			patrol_positions[i] = marker.global_position
			i += 1
		_zone_data["patrol_positions"] = patrol_positions
	
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func get_zone_data() -> Dictionary:
	return _zone_data

func _on_body_entered(body: Node2D) -> void:
	if not body is Player: return
	player_entered.emit(self)

func _on_body_exited(body: Node2D) -> void:
	if not body is Player: return
	player_exited.emit(self)
