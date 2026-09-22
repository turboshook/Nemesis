extends Area2D

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if not body is Player: return
	var player: Player = body
	# JAM CODE ALERT #
	SignalBus.player_reached_checkpoint.emit(
		get_parent().get_parent().name,
		global_position,
		player.body.scale.x
	)
	# JAM CODE ALERT #
