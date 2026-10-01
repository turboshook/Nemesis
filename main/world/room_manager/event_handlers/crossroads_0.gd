extends RoomEventHandler

var torches: Array[Node2D]
var backtrack_gate: Node2D 
var progress_gate: Node2D

func _on_initialize() -> void:
	torches = [
		_room.entities.get_node("WallTorch"),
	]
	backtrack_gate = _room.entities.get_node("Gate0")
	progress_gate = _room.entities.get_node("Gate1")
	if not Events.is_event_activated("AltarLit"):
		for torch: Node2D in torches:
			torch.set_fire_lit(false)
	if Events.is_event_activated("EntranceClosed"):
		backtrack_gate.close(true)
		progress_gate.open(true)

func _on_enter() -> void:
	if not Events.is_event_activated("AltarLit"): return
	if Events.is_event_activated("EntranceClosed"): return
	await _room.get_tree().create_timer(3.0).timeout
	if backtrack_gate.is_closed(): return
	Events.activate_event("EntranceClosed")
	backtrack_gate.close()
	progress_gate.open()

