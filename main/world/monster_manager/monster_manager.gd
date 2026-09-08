extends Node2D
class_name MonsterManager

@onready var monster: CharacterBody2D = $Monster

@onready var zone_0: Area2D = $Zone0
@onready var zone_0_initialization_markers: Array[MonsterInitializationMarker] = [
	$Zone0/MonsterInitializationMarker, 
	$Zone0/MonsterInitializationMarker2, 
	$Zone0/MonsterInitializationMarker3, 
	$Zone0/MonsterInitializationMarker4
]

func _ready() -> void:
	zone_0.body_entered.connect(_on_zone_0_body_entered)
	zone_0.body_exited.connect(_on_zone_0_body_exited)
	
	monster.global_position = Vector2.ZERO
	monster.reset_physics_interpolation()
	monster.set_paused(true)

func _on_zone_0_body_entered(_body: Node2D) -> void:
	zone_0_initialization_markers.shuffle()
	var patrol_positions: Array[Vector2] = []
	var selected_marker: MonsterInitializationMarker
	for marker: MonsterInitializationMarker in zone_0_initialization_markers:
		patrol_positions.append(marker.global_position)
		if marker.can_initialize_monster():
			selected_marker = marker
	
	monster.global_position = selected_marker.global_position
	monster.patrol_positions = patrol_positions
	monster.reset_physics_interpolation()
	monster.set_paused(false)
	# pass other data or something

func _on_zone_0_body_exited(_body: Node2D) -> void:
	monster.global_position = Vector2.ZERO
	monster.reset_physics_interpolation()
	monster.set_paused(true)
