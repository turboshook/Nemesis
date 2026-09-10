extends Node2D

@onready var area_2d: Area2D = $Area2D
@onready var squished: Sprite2D = $Squished

func _ready() -> void:
	area_2d.body_entered.connect(_on_area_2d_body_entered)
	area_2d.body_exited.connect(_on_area_2d_body_exited)

func _on_area_2d_body_entered(_body: Node2D) -> void:
	create_tween().tween_property(
		squished, "position:y", -33.0, 0.25
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

func _on_area_2d_body_exited(_body: Node2D) -> void:
	create_tween().tween_property(
		squished, "position:y", 32.0, 0.25
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
