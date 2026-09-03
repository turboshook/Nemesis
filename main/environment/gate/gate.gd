extends Node2D

@export var _start_closed: bool = true
@export var _open_upward: bool = true
@export_category("Toggle Sources")
@export var _switch: InteractableSwitch

@onready var collision: CollisionShape2D = $StaticBody2D/CollisionShape2D
@onready var gate_sprite: Sprite2D = $GateMask/GateSprite

var _closed: bool = true

func _ready() -> void:
	if _switch:
		_switch.switched_on.connect(_toggle_state)
		_switch.switched_off.connect(_toggle_state)
	if not _start_closed: _toggle_state()

func _toggle_state() -> void:
	_closed = !_closed
	if _closed: _close()
	else: _open()

func _open() -> void:
	var gate_target_position: Vector2 = Vector2(0.0, -32.0) * [-1, 1][int(_open_upward)]
	var gate_tween: Tween = create_tween()
	gate_tween.tween_property(
		gate_sprite, "position", gate_target_position, 0.25
	)
	collision.set_disabled.call_deferred(true)

func _close() -> void:
	var gate_tween: Tween = create_tween()
	gate_tween.tween_property(
		gate_sprite, "position", Vector2.ZERO, 0.25
	)
	collision.set_disabled.call_deferred(false)
