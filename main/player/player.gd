extends CharacterBody2D
class_name Player

const COLLISION_SHAPE_PROPERTIES: Dictionary = {
	"default": {
		"size": Vector2(10.0, 22.0),
		"position": Vector2(0.0, -11.0)
	},
	"sneak": {
		"size": Vector2(10.0, 12.0),
		"position": Vector2(0.0, -6.0)
	}
}
const LIGHT_FLICKER_PERIOD: float = 3.0

@export var world_camera: WorldCamera
@export var world_text_viewer: WorldTextViewer

@onready var finite_state_machine: FiniteStateMachine = $FiniteStateMachine

	# SFX #
@onready var footstep_sound_pool: SoundPool = $SFX/FootstepSoundPool
@onready var jump_sound: AudioStreamPlayer = $SFX/JumpSound
@onready var ledge_grab_sound: AudioStreamPlayer = $SFX/LedgeGrabSound
@onready var land_sound_pool: SoundPool = $SFX/LandSoundPool
@onready var throw_sound: AudioStreamPlayer = $SFX/ThrowSound
@onready var sneak_loop_sound: AudioStreamPlayer = $SFX/SneakLoopSound

	# NON-SCALE ADJUSTED #
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D
@onready var animations: AnimationPlayer = $AnimationPlayer
@onready var light: PointLight2D = $PlayerLight
@onready var audio_listener: AudioListener2D = $AudioListener2D
@onready var camera_transform: RemoteTransform2D = $CameraTransform

	# BODY #
@onready var body: Node2D = $Body
@onready var back_arm_sprite: Sprite2D = $Body/BackArmSprite
@onready var back_arm_carry_sprite: Sprite2D = $Body/BackArmCarrySprite
@onready var body_sprite: Sprite2D = $Body/BodySprite
@onready var front_arm_sprite: Sprite2D = $Body/FrontArmSprite
@onready var front_arm_carry_sprite: Sprite2D = $Body/FrontArmCarrySprite
@onready var front_ledge_ray_cast: RayCast2D = $Body/LedgeDetection/FrontLedgeRayCast
@onready var top_ledge_ray_cast: RayCast2D = $Body/LedgeDetection/TopLedgeRayCast
@onready var internal_ledge_collision_detector: RayCast2D = $Body/LedgeDetection/InternalLedgeCollisionDetector
@onready var character_body_pick_up_manager_2d: CharacterBodyPickUpManager2D = $Body/CharacterBodyPickUpManager2D
@onready var interactable_area_detection: Area2D = $Body/InteractableAreaDetection
@onready var sneak_ray_cast_left: RayCast2D = $SneakCollisionDetection/SneakRayCastLeft
@onready var sneak_ray_cast_right: RayCast2D = $SneakCollisionDetection/SneakRayCastRight
@onready var platform_ray_cast_left: RayCast2D = $PlatformDetection/PlatformRayCastLeft
@onready var platform_ray_cast_right: RayCast2D = $PlatformDetection/PlatformRayCastRight
@onready var climb_surface_detection: Area2D = $ClimbSurfaceDetection
@onready var interactable_indicator: Label = $InteractableIndicator
var _interactable_indicator_update_frame: int = 0
var _interaction_string_index: int = 0

	# UTILS #
@onready var throw_charge_display: Control = $ThrowChargeDisplay
@onready var throw_charge_meter_fill: ColorRect = $ThrowChargeDisplay/ThrowChargeMeterFill

var horizontal_input: float = 0.0
var current_climb_surface: Area2D
var current_interactable: InteractableArea2D
var throw_charge_time: float = 0.0

var _light_flicker_time: float = 0.0
var _dead: bool = false

	# DEBUG #
var _freecam: bool = false

@warning_ignore("unused_signal")
signal died # this is emitted in FSMState Died enter()

func _ready() -> void:
	
	finite_state_machine.initialize(self)
	
	climb_surface_detection.area_entered.connect(_on_climb_surface_detection_area_entered)
	climb_surface_detection.area_exited.connect(_on_climb_surface_detection_area_exited)
	interactable_area_detection.area_entered.connect(_on_interactable_area_entered)
	interactable_area_detection.area_exited.connect(_on_interactable_area_exited)
	
	camera_transform.remote_path = world_camera.get_path()
	
	DevUtils.init_command("freecam", _dev_utils_freecam)
	DevUtils.init_command("invis", _dev_utils_invis)
	DevUtils.init_command("kill", set_dead.bind(true))
	
	DevUtils.init_metric("player_state", func(): return finite_state_machine.current_state.name)
	DevUtils.init_metric("player_velocity", func(): return velocity)

func _physics_process(delta: float) -> void:
	
	_light_flicker_time += delta
	var sine_value: float = sin(_light_flicker_time * TAU / LIGHT_FLICKER_PERIOD)
	var target_scale: float = lerp(0.985, 1.0, (sine_value + 1.0) * 0.5)
	light.scale = Vector2.ONE * target_scale
	if _light_flicker_time >= LIGHT_FLICKER_PERIOD: _light_flicker_time -= LIGHT_FLICKER_PERIOD
	
	if _freecam: return
	
	finite_state_machine.physics_process(delta)
	
	if interactable_indicator.visible:
		_interactable_indicator_update_frame += 1
		if _interactable_indicator_update_frame % 2 == 0:
			interactable_indicator.position = Vector2(-16.0, -41.0) + Vector2(randf() * 2.0, randf() * 2.0)
		if _interactable_indicator_update_frame < 6: return
		var is_capital: bool = [true, false].pick_random()
		var random_char: String = Global.INTERACTION_STRING[_interaction_string_index]
		if is_capital: random_char = random_char.to_upper()
		interactable_indicator.text = random_char
		_interactable_indicator_update_frame = 0
		_interaction_string_index += 1
		if _interaction_string_index == Global.INTERACTION_STRING.length():
			_interaction_string_index = 0

func _input(event: InputEvent) -> void:
	
	if _freecam: return
	
	finite_state_machine.input(event)
	if event.is_action_pressed("menu"):
		SignalBus.vibration_created.emit(global_position, 1)
	elif event.is_action_pressed("escape"):
		SignalBus.vibration_created.emit(global_position, 2)

func update_body_face() -> void:
	if horizontal_input == 0.0: return
	var new_body_x_scale: float = sign(horizontal_input)
	if body.scale.x == new_body_x_scale: return
	body.scale.x = new_body_x_scale
	reset_physics_interpolation() # idk if this does anything for me here lol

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

func enable_sneak_collision(set_value: bool) -> void:
	var properties_key: String = "sneak" if set_value else "default"
	var collision_shape_properties: Dictionary = COLLISION_SHAPE_PROPERTIES[properties_key]
	collision_shape_2d.shape.size = collision_shape_properties.size
	collision_shape_2d.position = collision_shape_properties.position

func can_stand() -> bool:
	return not sneak_ray_cast_left.is_colliding() and not sneak_ray_cast_right.is_colliding()

func ledge_detected() -> bool:
	front_ledge_ray_cast.force_raycast_update()
	# ^ addresses Player being able to turn around on the same frame as they  
	# grab a ledge, putting them inside the wall
	if not front_ledge_ray_cast.is_colliding(): return false
	if front_ledge_ray_cast.get_collider().has_meta("platform"): return false
	if not (not internal_ledge_collision_detector.is_colliding() and top_ledge_ray_cast.is_colliding()): 
		return false
	return top_ledge_ray_cast.get_collision_normal() == Vector2.UP

func disable_ledge_detection(disable_time: float) -> void:
	disable_time = clamp(disable_time, 0.01, 1.0)
	front_ledge_ray_cast.enabled = false
	await get_tree().create_timer(disable_time).timeout
	front_ledge_ray_cast.enabled = true

func attempt_ignore_platforms() -> void:
	if not platform_ray_cast_left.is_colliding() and not platform_ray_cast_right.is_colliding():
		return
	var platforms: Array[StaticBody2D] = []
	for raycast: RayCast2D in [platform_ray_cast_left, platform_ray_cast_right]:
		if not raycast.is_colliding(): continue
		var collider: Object = raycast.get_collider()
		if not collider is StaticBody2D: continue
		if not collider.has_meta("platform"): continue
		platforms.append(collider)
		add_collision_exception_with(collider)
	if platforms.size() == 0: return
	await get_tree().create_timer(0.25).timeout
	for platform: StaticBody2D in platforms:
		remove_collision_exception_with(platform)

func can_climb() -> bool:
	return is_instance_valid(current_climb_surface)

func _on_climb_surface_detection_area_entered(area: Area2D) -> void:
	if not area.has_meta("climb_surface"): return
	current_climb_surface = area

func _on_climb_surface_detection_area_exited(_area: Area2D) -> void:
	current_climb_surface = null
	for area: Area2D in climb_surface_detection.get_overlapping_areas():
		if area.has_meta("climb_surface"):
			current_climb_surface = area
			break

func _on_interactable_area_entered(_area: Area2D) -> void:
	current_interactable = interactable_area_detection.get_overlapping_areas()[0]
	interactable_indicator.visible = current_interactable.has_meta("show_text")

func _on_interactable_area_exited(_area: Area2D) -> void:
	if interactable_area_detection.get_overlapping_areas().size() == 0:
		current_interactable = null
		interactable_indicator.visible = false
	else: current_interactable = interactable_area_detection.get_overlapping_areas()[0]

func attempt_interact() -> void:
	if not is_instance_valid(current_interactable): return
	current_interactable.interact()

func is_holding_interaction() -> bool:
	if not is_instance_valid(current_interactable): return false
	return current_interactable.is_interaction_held()

func get_aim_direction() -> Vector2:
	var directional_input: Vector2 = Vector2(
		Input.get_axis("input_left", "input_right"),
		Input.get_axis("input_up", "input_down")
	).normalized()
	if directional_input.y < 0.0:
		return Vector2.UP
	elif directional_input.y > 0.0:
		return Vector2.DOWN
	else: return (Vector2(4.0 * body.scale.x, -1.0)).normalized()

func set_dead(set_value: bool) -> void:
	_dead = set_value
	if _dead: finite_state_machine.change_state("Dead")
	else: finite_state_machine.change_state("Idle")

func is_dead() -> bool: 
	return _dead

func _dev_utils_freecam() -> String:
	_freecam = !_freecam
	world_camera.toggle_freecam()
	if _freecam: 
		camera_transform.remote_path = NodePath("")
		return "ENABLED"
	camera_transform.remote_path = world_camera.get_path()
	return "DISABLED"

func _dev_utils_invis() -> String:
	_dead = !_dead
	return "ENABLED" if _dead else "DISABLED"













