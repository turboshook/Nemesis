extends InteractableSwitch
class_name ToggleSwitch

@onready var interactable_area: InteractableArea2D = $InteractableArea2D
@onready var test_sprite: Polygon2D = $TestSprite

var _on: bool = false

func _ready() -> void:
	interactable_area.interaction_detected.connect(_on_interaction_detected)

func _on_interaction_detected() -> void:
	_toggle_state()

func _toggle_state() -> void:
	_on = !_on
	if _on: 
		test_sprite.color = Color.GREEN
		switched_on.emit()
	else: 
		test_sprite.color = Color.RED
		switched_off.emit()
