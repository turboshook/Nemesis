extends CharacterBody2D
class_name Player

@export var world_camera: WorldCamera

@onready var finite_state_machine: FiniteStateMachine = $FiniteStateMachine
@onready var body: Node2D = $Body
@onready var sprite: Polygon2D = $Body/TestSprite
@onready var character_body_pick_up_manager_2d: CharacterBodyPickUpManager2D = $Body/CharacterBodyPickUpManager2D
@onready var interactable_area_detection: Area2D = $Body/InteractableAreaDetection

var _horizontal_input: float = 0.0
var _throw_charge: float = 0.0

var current_interactable: InteractableArea2D

func _ready() -> void:
	
	finite_state_machine.initialize(self)
	
	interactable_area_detection.area_entered.connect(_on_interactable_area_entered)
	interactable_area_detection.area_exited.connect(_on_interactable_area_exited)
	
	DevUtils.init_metric("player_state", func(): return finite_state_machine.current_state.name)
	DevUtils.init_metric("player_velocity", func(): return velocity)

func _physics_process(delta: float) -> void:
	finite_state_machine.physics_process(delta)
	if is_instance_valid(world_camera):
		world_camera.update_position(global_position)

func _input(event: InputEvent) -> void:
	finite_state_machine.input(event)

# Get the absolute move input values across the Player-controlled axis.
# In the case of a platformer, this is the x-axis.
func get_move_input() -> void:
	_horizontal_input = Input.get_axis("input_left", "input_right")

# Returns a boolean value concerning the existance of Player inputs only, not velocity.
func has_move_input() -> bool:
	return (_horizontal_input != 0.0)

func update_body_face() -> void:
	if _horizontal_input == 0.0: return
	body.scale.x = sign(_horizontal_input)

# Translate absolute movement values to adjusted velocity values
func apply_move_acceleration(delta: float) -> void:
	var accel_modifier: float = Global.PlayerConstants.MOVE_ACCELERATION if is_on_floor() else Global.PlayerConstants.AIRBORNE_ACCELERATION
	var opposite_direction_modifier: float = 1.0
	if sign(velocity.x) != sign(_horizontal_input) and (velocity.x != 0.0 and _horizontal_input != 0.0):
		opposite_direction_modifier = 4.0
	velocity.x = move_toward(
		velocity.x, 
		_horizontal_input * Global.PlayerConstants.BASE_MOVE_SPEED, 
		accel_modifier * opposite_direction_modifier * delta 
	)

# Translate absolute movement values to adjusted velocity values
func apply_move_friction(delta: float) -> void:
	var friction_modifier: float = Global.PlayerConstants.MOVE_FRICTION if is_on_floor() else Global.PlayerConstants.AIRBORNE_FRICTION
	velocity.x = move_toward(velocity.x, 0.0, friction_modifier * delta)

# Apply custom gravity values to velocity
func apply_gravity(delta: float, accel_modifier: float = 1.0, limit_modifier: float = 1.0) -> void:
	velocity.y += _get_gravity() * accel_modifier * delta
	velocity.y = min(velocity.y, Global.PlayerConstants.MAX_FALL_SPEED * limit_modifier)

# Pick the right gravity for the job
func _get_gravity() -> float:
	if velocity.y > 0.0: return Global.PlayerConstants.FALL_GRAVITY
	return Global.PlayerConstants.JUMP_GRAVITY

func _on_interactable_area_entered(_area: Area2D) -> void:
	current_interactable = interactable_area_detection.get_overlapping_areas()[0]

func _on_interactable_area_exited(_area: Area2D) -> void:
	if interactable_area_detection.get_overlapping_areas().size() == 0:
		# TODO potentially force stop holdable InteractionArea2Ds here?
		current_interactable = null
	else: current_interactable = interactable_area_detection.get_overlapping_areas()[0]

func attempt_interact() -> void:
	if not is_instance_valid(current_interactable): return
	current_interactable.interact()

func is_holding_interaction() -> bool:
	if not is_instance_valid(current_interactable): return false
	return current_interactable.is_interaction_held()

func increment_throw_charge(delta: float) -> void:
	_throw_charge = clamp(_throw_charge + delta, 0.0, 1.0)

func reset_throw_charge() -> void:
	_throw_charge = 0.0

func get_aim_direction() -> Vector2:
	var directional_input: Vector2 = Vector2(
		Input.get_axis("input_left", "input_right"),
		Input.get_axis("input_up", "input_down")
	).normalized()
	if directional_input.y < 0.0:
		return Vector2.UP
	elif directional_input.y > 0.0:
		return Vector2.DOWN
	else: return (Vector2(2.0, -1.0) * body.scale.x).normalized()
