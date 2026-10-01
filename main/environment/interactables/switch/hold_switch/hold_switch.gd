extends InteractableSwitch
class_name HoldSwitch

@export_range(0.05, 10.0, 0.05) var _energy_build_time: float = 1.0
@export_range(0.0, 10.0, 0.05) var _energy_decay_time: float = 0.0

@onready var interactable_area: InteractableArea2D = $InteractableArea2D
@onready var wheel_interior_sprite: Sprite2D = $WheelInteriorSprite
@onready var highlight_sprite: Sprite2D = $WheelInteriorSprite/HighlightSprite
@onready var crank_loop_sound: AudioStreamPlayer2D = $CrankLoopSound

var _current_energy: float = 0.0
var _paused: bool = false

func _physics_process(delta: float) -> void:
	if _paused: return
	if interactable_area.is_interaction_held() and _current_energy < 1.0: 
		update_energy(delta/_energy_build_time)
		SignalBus.vibration_created.emit(global_position, 1)
		if not crank_loop_sound.is_playing(): 
			crank_loop_sound.play(
				randf_range(1.35, crank_loop_sound.stream.get_length())
			)
	elif not interactable_area.is_interaction_held() and _current_energy > 0.0:
		if _energy_decay_time == 0.0: return # don't do math if there is no intended decay
		update_energy(-(delta/_energy_decay_time))
		if not crank_loop_sound.is_playing(): 
			crank_loop_sound.play(
				randf_range(1.35, crank_loop_sound.stream.get_length())
			)
	else: crank_loop_sound.stop()

func update_energy(amount: float) -> void:
	# determine whether energy is increasing or decreasing
	var prev_energy: float = _current_energy
	_current_energy = clamp(_current_energy + amount, 0.0, 1.0)
	
	if prev_energy == _current_energy: return
	var rotation_increment: float = (_current_energy - prev_energy) * 4.0
	wheel_interior_sprite.rotation += rotation_increment
	
	if _current_energy == 1.0:
		highlight_sprite.modulate = ON_COLOR
		switched_on.emit()
	elif _current_energy == 0.0 and highlight_sprite.modulate == ON_COLOR:
		highlight_sprite.modulate = OFF_COLOR
		switched_off.emit()

func get_current_energy() -> float:
	return _current_energy

func set_paused(set_value: bool) -> void:
	_paused = set_value
	if _paused: crank_loop_sound.stop()
