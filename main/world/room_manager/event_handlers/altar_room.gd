extends RoomEventHandler

var torches: Array[Node2D]
var fire_particles: Array[CPUParticles2D]
var switch: ToggleSwitch
var torches_lit_sound: AudioStreamPlayer

func _on_initialize() -> void:
	torches = [
		_room.entities.get_node("WallTorch"),
		_room.entities.get_node("WallTorch2")
	]
	fire_particles = [
		_room.entities.get_node("FireParticles0"),
		_room.entities.get_node("FireParticles1")
	]
	switch = _room.entities.get_node("ToggleSwitch")
	torches_lit_sound = _room.utils.get_node("AudioStreamPlayer")
	if not Events.is_event_activated("AltarLit"):
		switch.switched_on.connect(_on_switch_switched_on)
		for torch: Node2D in torches:
			torch.set_fire_lit(false)

func _on_switch_switched_on() -> void:
	Events.activate_event("AltarLit")
	torches[0].set_fire_lit(true)
	torches[1].set_fire_lit(true)
	fire_particles[0].set_emitting(true)
	fire_particles[1].set_emitting(true)
	torches_lit_sound.play()
	switch.switched_on.disconnect(_on_switch_switched_on)
