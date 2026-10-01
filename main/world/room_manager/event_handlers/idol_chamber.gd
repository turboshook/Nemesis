extends RoomEventHandler

var torches: Array[Node2D]
var statue_face: Sprite2D

func _on_initialize() -> void:
	torches = [
		_room.entities.get_node("WallTorch"),
		_room.entities.get_node("WallTorch2"),
		_room.entities.get_node("WallTorch3"),
		_room.entities.get_node("WallTorch4"),
		_room.entities.get_node("WallTorch5"),
		_room.entities.get_node("WallTorch6")
	]
	statue_face = _room.entities.get_node("StatueFace")
	if not Events.is_event_activated("AltarLit"):
		for torch: Node2D in torches:
			torch.set_fire_lit(false)
		Events.event_activated.connect(_on_event_activated)
	else: statue_face.visible = false

func _on_enter() -> void:
	if not Events.is_event_activated("AltarLit"): return
	if not AudioManager.statue_room_loop.is_playing(): return
	await _room.create_tween().tween_property(
		AudioManager.statue_room_loop, "volume_linear", 0.0, 0.5
	).finished
	AudioManager.statue_room_loop.stop()

func _on_event_activated(event_key: String) -> void:
	if event_key != "AltarLit": return
	for torch: Node2D in torches:
		torch.set_fire_lit(true)
	statue_face.visible = false
	Events.event_activated.disconnect(_on_event_activated)
