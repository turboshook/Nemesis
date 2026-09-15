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
		_switch.switched_on.connect(open)
		_switch.switched_off.connect(close)
	if not _start_closed: open()

func open() -> void:
	var gate_target_position: Vector2 = Vector2(0.0, -32.0) * [-1, 1][int(_open_upward)]
	var gate_tween: Tween = create_tween()
	gate_tween.tween_property(
		gate_sprite, "position", gate_target_position, 0.25
	)
	collision.set_disabled.call_deferred(true)
	_closed = false
	SignalBus.vibration_created.emit(global_position, 2)

func close() -> void:
	var gate_tween: Tween = create_tween()
	gate_tween.tween_property(
		gate_sprite, "position", Vector2.ZERO, 0.25
	)
	collision.set_disabled.call_deferred(false)
	_closed = true
	SignalBus.vibration_created.emit(global_position, 2)

func is_closed() -> bool:
	return _closed
