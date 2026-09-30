extends Node

@warning_ignore("unused_signal")
signal vibration_created(vibration_position: Vector2, priority: int)
@warning_ignore("unused_signal")
signal player_reached_checkpoint(room_key: String, respawn_global_position: Vector2, body_scale_x: float)
@warning_ignore("unused_signal")
signal show_text_requested(text: String)
@warning_ignore("unused_signal")
signal game_end_reached
