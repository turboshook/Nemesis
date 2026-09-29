extends Node2D

@export_category("Behavior")
@export var _start_open: bool = false
@export var _open_upward: bool = false
@export_category("Event")
@export var _is_event: bool = false
@export_category("Toggle Sources")
@export var _switch: InteractableSwitch

@onready var collision: CollisionShape2D = $StaticBody2D/CollisionShape2D
@onready var gate_sprite: Sprite2D = $GateMask/GateSprite
@onready var _event_key: String = str(
		get_parent().get_parent().name, "/", get_parent().name, "/", name
	)
@onready var open_sound: AudioStreamPlayer2D = $OpenSound
@onready var close_sound: AudioStreamPlayer2D = $CloseSound
@onready var player_detector_2d: PlayerDetector2D = $PlayerDetector2D

var _closed: bool = true

func _ready() -> void:
	if _is_event:
		if Events.is_event_activated(_event_key):
			if _start_open: close(true)
			else: open(true)
	if _start_open: open(true)
	if _switch:
		_switch.switched_on.connect(open)
		_switch.switched_off.connect(close)

func open(instant: bool = false) -> void:
	var gate_target_position: Vector2 = Vector2(0.0, -32.0) * [-1, 1][int(_open_upward)]
	collision.set_disabled.call_deferred(true)
	_closed = false
	if _is_event: Events.activate_event(_event_key)
	if not instant:
		create_tween().tween_property(
			gate_sprite, "position", gate_target_position, 0.25
		)
		open_sound.play(0.4)
		SignalBus.vibration_created.emit(global_position - Vector2(0.0, 16.0), 2)
	else: gate_sprite.position = gate_target_position

func close(instant: bool = false) -> void:
	if player_detector_2d.can_see_player(): 
		await player_detector_2d.body_exited
	collision.set_disabled.call_deferred(false)
	_closed = true
	if _is_event: Events.activate_event(_event_key)
	if not instant:
		create_tween().tween_property(
			gate_sprite, "position", Vector2.ZERO, 0.25
		)
		close_sound.play(0.15)
		SignalBus.vibration_created.emit(global_position - Vector2(0.0, 16.0), 2)
	else: gate_sprite.position = Vector2.ZERO

func is_closed() -> bool:
	return _closed
