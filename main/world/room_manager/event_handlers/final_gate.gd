extends RoomEventHandler

var _player_detector: PlayerDetector2D
var _hold_switch: HoldSwitch
var _exit_gate: Node2D

func _on_initialize() -> void:
	_player_detector = _room.utils.get_node("PlayerDetector2D")
	_player_detector.body_entered.connect(_on_player_detector_body_entered)
	_hold_switch = _room.entities.get_node("HoldSwitch")
	_exit_gate = _room.entities.get_node("Gate")

func _on_player_detector_body_entered(_body: Node2D) -> void:
	if _exit_gate.is_closed(): return
	_hold_switch.set_paused(true)
	SignalBus.game_end_reached.emit()

