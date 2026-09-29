extends Node2D

@onready var light: PointLight2D = $PointLight2D
@onready var fire_texture: Sprite2D = $FireTexture
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _ready() -> void:
	animation_player.play("Default")
	animation_player.seek(randf_range(0.0, 0.8))

func set_fire_lit(set_value: bool) -> void:
	light.visible = set_value
	fire_texture.visible = set_value
