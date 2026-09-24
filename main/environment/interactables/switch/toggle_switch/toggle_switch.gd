extends InteractableSwitch
class_name ToggleSwitch

@export_range(0.0, 1.0, 0.05) var signal_delay: float = 0.2

@onready var interactable_area: InteractableArea2D = $InteractableArea2D
@onready var handle_sprite: Sprite2D = $HandleSprite
@onready var base_sprite: Sprite2D = $BaseSprite
@onready var highlight_sprite: Sprite2D = $HighlightSprite
@onready var switch_sound: AudioStreamPlayer2D = $SwitchSound

var _on: bool = false

func _ready() -> void:
	interactable_area.interaction_detected.connect(_on_interaction_detected)

func _on_interaction_detected() -> void:
	_toggle_state()

func _toggle_state() -> void:
	_on = !_on
	var handle_rotate_target: float = 45.0 if _on else -45.0
	create_tween().tween_property(handle_sprite, "rotation_degrees", handle_rotate_target, 0.25)
	highlight_sprite.modulate = ON_COLOR if _on else OFF_COLOR
	SignalBus.vibration_created.emit(global_position, 1)
	switch_sound.play(0.16)
	if signal_delay != 0.0:
		await get_tree().create_timer(signal_delay).timeout
	if _on: switched_on.emit()
	else: switched_off.emit()
