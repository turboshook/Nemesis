extends Control
class_name IntroductionScreen

const BY_LINE_TEXT: String = "a game by turboshook \nand GhostSignalsAudio"

@onready var by_line: Label = $ByLine
@onready var version: Label = $Version
@onready var screen_fade: ColorRect = $ScreenFade

signal intro_finished

func _ready() -> void:
	by_line.text = BY_LINE_TEXT
	by_line.visible_characters = 0
	version.text = str("v", ProjectSettings.get_setting("application/config/version"))
	version.visible_characters = 0
	show_intro()

func show_intro() -> void:
	await get_tree().create_timer(1.0).timeout
	create_tween().tween_property(
		version, "visible_ratio", 1.0, 0.5
	)
	await create_tween().tween_property(
		by_line, "visible_ratio", 1.0, 2.0
	).finished
	await get_tree().create_timer(2.0).timeout
	await create_tween().tween_property(
		screen_fade, "color:a", 1.0, 0.5
	).finished
	intro_finished.emit()
