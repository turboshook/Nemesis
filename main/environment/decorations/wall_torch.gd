extends Node2D

@onready var light: PointLight2D = $PointLight2D
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	animation_player.play("Default")
	animation_player.seek(randf_range(0.0, 0.8))
