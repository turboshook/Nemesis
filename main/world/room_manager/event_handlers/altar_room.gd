extends RoomEventHandler

var torches: Array[Node2D]
var switch: ToggleSwitch

func _on_initialize() -> void:
	torches = [
		_room.entities.get_node("WallTorch"),
		_room.entities.get_node("WallTorch2")
	]
	switch = _room.entities.get_node("ToggleSwitch")
	if not Events.is_event_activated("AltarLit"):
		switch.switched_on.connect(_on_switch_switched_on)
		for torch: Node2D in torches:
			torch.set_fire_lit(false)

func _on_switch_switched_on() -> void:
	Events.activate_event("AltarLit")
	for torch: Node2D in torches:
		torch.set_fire_lit(true)
	switch.switched_on.disconnect(_on_switch_switched_on)
