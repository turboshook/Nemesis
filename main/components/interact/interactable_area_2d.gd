@tool
extends Area2D
class_name InteractableArea2D

@export var _hold: bool = false
var _interaction_held: bool = false

signal interaction_detected
signal interaction_ended

func _ready() -> void:
	set_collision_layer_value(1, false)
	set_collision_layer_value(30, true)
	set_collision_mask_value(1, false)

func interact() -> void:
	interaction_detected.emit()
	if _hold: _interaction_held = true

func stop_interact() -> void:
	interaction_ended.emit()
	_interaction_held = false

func is_interaction_held() -> bool:
	return _interaction_held

# TODO allow Player to highlight the current targeted interactable
@warning_ignore("unused_parameter")
func set_highlight(set_value: bool) -> void:
	pass
