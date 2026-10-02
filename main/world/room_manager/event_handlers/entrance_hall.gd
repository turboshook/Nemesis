extends RoomEventHandler

func _on_exit() -> void:
	if Events.is_event_activated("LeftEntranceHall"): return
	AudioManager.statue_room_loop.volume_linear = 0.0
	AudioManager.statue_room_loop.play()
	_room.create_tween().tween_property(
		AudioManager.statue_room_loop, "volume_linear", 1.0, 2.0
	)
	Events.activate_event("LeftEntranceHall")

