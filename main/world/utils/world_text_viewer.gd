extends Control
class_name WorldTextViewer

@onready var background: ColorRect = $Background
@onready var label: Label = $Label
@onready var text_sound: AudioStreamPlayer = $TextSound

var _showing_text: bool = false

func _ready() -> void:
	SignalBus.show_text_requested.connect(show_text)

func _input(event: InputEvent) -> void:
	if event.is_action("action_1") and label.visible_ratio == 1.0:
		_clear_text()

func show_text(text: String) -> void:
	if label.self_modulate.a != 1.0: return
	_showing_text = true
	label.text = text.replace("\r", "")
	label.visible_ratio = 0.0
	text_sound.play(0.4)
	create_tween().tween_property(
		background, "color:a", 0.5, 0.5
	)
	await create_tween().tween_property(
		label, "visible_ratio", 1.0, text.length() * (1.0 / 16.0)
	).finished

func _clear_text() -> void:
	_showing_text = false
	create_tween().tween_property(
		background, "color:a", 0.0, 0.5
	)
	await create_tween().tween_property(
		label, "self_modulate:a", 0.0, 0.5
	).finished
	label.text = ""
	label.visible_ratio = 0.0
	label.self_modulate.a = 1.0

func is_showing_text() -> bool:
	return _showing_text
