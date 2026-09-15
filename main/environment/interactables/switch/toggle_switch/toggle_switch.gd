extends InteractableSwitch
class_name ToggleSwitch

@export_range(0.0, 1.0, 0.05) var signal_delay: float = 0.2

@onready var interactable_area: InteractableArea2D = $InteractableArea2D
@onready var test_sprite: Polygon2D = $TestSprite

var _on: bool = false

func _ready() -> void:
	interactable_area.interaction_detected.connect(_on_interaction_detected)

func _on_interaction_detected() -> void:
	_toggle_state()

func _toggle_state() -> void:
	_on = !_on
	test_sprite.color = Color.GREEN if _on else Color.RED
	SignalBus.vibration_created.emit(global_position, 1)
	if signal_delay != 0.0:
		await get_tree().create_timer(signal_delay).timeout
	if _on: switched_on.emit()
	else: switched_off.emit()
