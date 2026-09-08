extends Node2D
class_name CharacterBodyPickUpManager2D

@export var pick_up_detection_area: Area2D
@export var held_body_anchor: Marker2D
var _world_obstruction_check: RayCast2D

var _pick_up_component: CharacterBodyPickUpComponent2D

func _ready() -> void:
	if not pick_up_detection_area:
		push_warning("CharacterBodyPickUpManager2D @ _ready(): No pick_up_detection_area Area2D provided.")
		return
	if not held_body_anchor:
		push_warning("CharacterBodyPickUpManager2D @ _ready(): No held_body_anchor Marker2D provided.")
		return
	
	pick_up_detection_area.set_collision_layer_value(1, false)
	pick_up_detection_area.set_collision_mask_value(1, false)
	pick_up_detection_area.set_collision_mask_value(31, true)
	
	_world_obstruction_check = RayCast2D.new()
	add_child(_world_obstruction_check)
	_world_obstruction_check.target_position = held_body_anchor.position + Vector2.RIGHT

func has_pick_up_component() -> bool:
	return is_instance_valid(_pick_up_component)

func grab_component_detected() -> bool:
	return pick_up_detection_area.get_overlapping_areas().size() > 0

func is_body_picked_up() -> bool:
	return is_instance_valid(_pick_up_component)

func attempt_grab() -> void:
	if not is_instance_valid(pick_up_detection_area):
		push_warning("CharacterBodyPickUpManager2D @ attempt_grab(): No pick_up_detection_area Area2D provided.")
		return
	_pick_up_component = pick_up_detection_area.get_overlapping_areas()[0]
	_pick_up_component.enable_character_body_physics(false)
	var character_body: CharacterBody2D = _pick_up_component.get_character_body()
	character_body.reparent(held_body_anchor)
	character_body.set_deferred("position", Vector2.ZERO)
	character_body.reset_physics_interpolation.call_deferred()

func attempt_release(release_velocity: Vector2 = Vector2.ZERO) -> void:
	if not is_body_picked_up(): return
	
	# extremely temp #
	var temp_parent: Node2D = get_parent().get_parent().get_parent() # :^]
	# this is temporary ^ #
	# TODO get the current room's instance container/entity container/idk
	
	# TODO world obstruction check?
	
	_pick_up_component.enable_character_body_physics(true)
	var character_body: CharacterBody2D = _pick_up_component.get_character_body()
	var original_position: Vector2 = character_body.global_position
	character_body.reparent.call_deferred(temp_parent)
	character_body.set_deferred("global_position", original_position)
	character_body.reset_physics_interpolation.call_deferred()
	character_body.velocity = release_velocity
	_pick_up_component = null

func attempt_throw() -> void:
	if not is_body_picked_up(): return

