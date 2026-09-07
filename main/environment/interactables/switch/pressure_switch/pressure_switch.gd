extends InteractableSwitch
class_name PressureSwitch

@onready var collision_detection: Area2D = $CollisionDetection
@onready var test_sprite: Polygon2D = $TestSprite

func _ready() -> void:
	collision_detection.body_entered.connect(_on_collision_detection_body_entered)
	collision_detection.body_exited.connect(_on_collision_detection_body_exited)

func _on_collision_detection_body_entered(_body: Node2D) -> void:
	if collision_detection.get_overlapping_bodies().size() > 1: return
	test_sprite.color = Color.GREEN
	switched_on.emit()

func _on_collision_detection_body_exited(_body: Node2D) -> void:
	if collision_detection.get_overlapping_bodies().size() > 0: return
	test_sprite.color = Color.RED
	switched_off.emit()
