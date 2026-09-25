extends Control

@onready var background: ColorRect = $Background
@onready var logo: TextureRect = $CenterContainer/Logo

func play_animation() -> void:
	logo.visible = true
	await get_tree().create_timer(3.0).timeout
	create_tween().tween_property(
		background, "color:a", 1.0, 3.0
	)
	await get_tree().create_timer(5.0).timeout
