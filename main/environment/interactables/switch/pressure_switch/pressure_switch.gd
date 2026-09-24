extends InteractableSwitch
class_name PressureSwitch

@onready var collision_detection: Area2D = $CollisionDetection
@onready var button_rect: Polygon2D = $ButtonRect
@onready var base_sprite: Sprite2D = $BaseSprite
@onready var highlight_sprite: Sprite2D = $HighlightSprite
@onready var press_sound: AudioStreamPlayer2D = $PressSound

@export_range(0.0, 1.0, 0.05) var signal_delay: float = 0.2

func _ready() -> void:
	collision_detection.body_entered.connect(_on_collision_detection_body_entered)
	collision_detection.body_exited.connect(_on_collision_detection_body_exited)
	collision_detection.area_entered.connect(_on_collision_detection_area_entered)
	collision_detection.area_exited.connect(_on_collision_detection_area_exited)

func _on_collision_detection_body_entered(_body: Node2D) -> void:
	if collision_detection.get_overlapping_bodies().size() > 1: return
	elif collision_detection.get_overlapping_areas().size() > 0: return
	highlight_sprite.modulate = ON_COLOR
	button_rect.visible = false
	press_sound.play(0.33)
	if signal_delay != 0.0:
		await get_tree().create_timer(signal_delay).timeout
	switched_on.emit()
	SignalBus.vibration_created.emit(global_position, 1)

func _on_collision_detection_body_exited(_body: Node2D) -> void:
	if collision_detection.get_overlapping_bodies().size() > 0: return
	elif collision_detection.get_overlapping_areas().size() > 0: return
	highlight_sprite.modulate = OFF_COLOR
	button_rect.visible = true
	if signal_delay != 0.0:
		await get_tree().create_timer(signal_delay).timeout
	switched_off.emit()
	SignalBus.vibration_created.emit(global_position, 1)

func _on_collision_detection_area_entered(area: Area2D) -> void:
	if not area.monitorable: return # have to do this when reparenting pick up objects, no clue why
	if collision_detection.get_overlapping_areas().size() > 1: return
	if collision_detection.get_overlapping_bodies().size() > 0: return
	highlight_sprite.modulate = ON_COLOR
	button_rect.visible = false
	press_sound.play(0.33)
	if signal_delay != 0.0:
		await get_tree().create_timer(signal_delay).timeout
	switched_on.emit()
	SignalBus.vibration_created.emit(global_position, 1)

func _on_collision_detection_area_exited(_area: Area2D) -> void:
	if collision_detection.get_overlapping_areas().size() > 0: return
	elif collision_detection.get_overlapping_bodies().size() > 0: return
	highlight_sprite.modulate = OFF_COLOR
	button_rect.visible = true
	if signal_delay != 0.0:
		await get_tree().create_timer(signal_delay).timeout
	switched_off.emit()
	SignalBus.vibration_created.emit(global_position, 1)
