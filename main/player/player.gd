extends CharacterBody2D
class_name Player

@export var world_camera: WorldCamera

@onready var finite_state_machine: FiniteStateMachine = $FiniteStateMachine
@onready var body: Node2D = $Body
@onready var sprite: Polygon2D = $Body/TestSprite
@onready var front_ledge_ray_cast: RayCast2D = $Body/LedgeDetection/FrontLedgeRayCast
@onready var top_ledge_ray_cast: RayCast2D = $Body/LedgeDetection/TopLedgeRayCast
@onready var character_body_pick_up_manager_2d: CharacterBodyPickUpManager2D = $Body/CharacterBodyPickUpManager2D
@onready var interactable_area_detection: Area2D = $Body/InteractableAreaDetection
@onready var platform_ray_cast_left: RayCast2D = $PlatformDetection/PlatformRayCastLeft
@onready var platform_ray_cast_right: RayCast2D = $PlatformDetection/PlatformRayCastRight

var horizontal_input: float = 0.0
var _throw_charge: float = 0.0

var current_interactable: InteractableArea2D

func _ready() -> void:
	
	finite_state_machine.initialize(self)
	
	interactable_area_detection.area_entered.connect(_on_interactable_area_entered)
	interactable_area_detection.area_exited.connect(_on_interactable_area_exited)
	
	DevUtils.init_metric("player_state", func(): return finite_state_machine.current_state.name)
	DevUtils.init_metric("player_velocity", func(): return velocity)
	DevUtils.init_metric("player_ledge_detected", ledge_detected)

func _physics_process(delta: float) -> void:
	finite_state_machine.physics_process(delta)
	if is_instance_valid(world_camera):
		world_camera.update_position(global_position)

func _input(event: InputEvent) -> void:
	finite_state_machine.input(event)

func update_body_face(new_body_x_scale: float) -> void:
	new_body_x_scale = roundf(clamp(new_body_x_scale, -1.0, 1.0))
	if new_body_x_scale == 0.0: return
	if body.scale.x == new_body_x_scale: return
	body.scale.x = new_body_x_scale

# Translate absolute movement values to adjusted velocity values
func apply_move_acceleration(delta: float) -> void:
	var accel_modifier: float = Global.PlayerConstants.MOVE_ACCELERATION if is_on_floor() else Global.PlayerConstants.AIRBORNE_ACCELERATION
	var opposite_direction_modifier: float = 1.0
	if sign(velocity.x) != sign(horizontal_input) and (velocity.x != 0.0 and horizontal_input != 0.0):
		opposite_direction_modifier = 4.0
	velocity.x = move_toward(
		velocity.x, 
		horizontal_input * Global.PlayerConstants.BASE_MOVE_SPEED, 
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

func ledge_detected() -> bool:
	if not front_ledge_ray_cast.is_colliding() or not top_ledge_ray_cast.is_colliding(): 
		return false
	return top_ledge_ray_cast.get_collision_normal() == Vector2.UP

func attempt_ignore_platforms() -> void:
	if not platform_ray_cast_left.is_colliding() and not platform_ray_cast_right.is_colliding():
		return
	var platforms: Array[StaticBody2D] = []
	for raycast: RayCast2D in [platform_ray_cast_left, platform_ray_cast_right]:
		if not raycast.is_colliding(): continue
		var collider: Object = raycast.get_collider()
		if not collider is StaticBody2D: continue
		if not "Platform" in collider.name: continue #              :P
		platforms.append(collider)
		add_collision_exception_with(collider)
	if platforms.size() == 0: return
	await get_tree().create_timer(0.1).timeout
	for platform: StaticBody2D in platforms:
		remove_collision_exception_with(platform)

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
	else: return (Vector2(2.0 * body.scale.x, -1.0)).normalized()
