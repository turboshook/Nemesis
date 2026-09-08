extends Area2D
class_name CharacterBodyPickUpComponent2D

@export_category("CharacterBody2D Physics Behavior")
@export_range(0.1, 32.0, 0.1) var _bounce_threshold: float = 4.0
@export_range(0.05, 1.0, 0.01) var _bounce_modifier: float = 0.5

var _character_body: CharacterBody2D 
var _simulate_physics: bool = true

func _init() -> void:
	set_collision_layer_value(1, false)
	set_collision_layer_value(31, true)
	set_collision_mask_value(1, false)

# TODO
# config warnings ensuring that parent scene is CharacterBody2D to be grabbed

func _ready() -> void:
	_character_body = get_parent()
	_character_body.set_collision_layer_value(1, false)
	#_character_body.set_collision_layer_value(31, true)

func _physics_process(delta: float) -> void:
	if not is_instance_valid(_character_body): return
	if not _simulate_physics: return
	var prev_velocity: Vector2 = _character_body.velocity
	apply_move_friction(delta)
	if !_character_body.is_on_floor():
		apply_gravity(delta)
	_character_body.move_and_slide()
	if _character_body.is_on_ceiling():
		_character_body.velocity.y = 0.0
	if _character_body.is_on_wall():
		_character_body.velocity.x = -prev_velocity.x * _bounce_modifier
	if _character_body.is_on_floor() and prev_velocity.y >= _bounce_threshold:
		_character_body.velocity.y = -prev_velocity.y * _bounce_modifier

func get_character_body() -> CharacterBody2D:
	return _character_body

# This velocity code is taken directly from player.gd 
# to match the physical properties of the Player movement

# Translate absolute movement values to adjusted velocity values
func apply_move_friction(delta: float) -> void:
	var friction_modifier: float = (
		Global.PlayerConstants.MOVE_FRICTION if _character_body.is_on_floor() \
		else Global.PlayerConstants.AIRBORNE_FRICTION
	) * 0.8
	_character_body.velocity.x = move_toward(
		_character_body.velocity.x, 0.0, friction_modifier * delta
	)

# Apply custom gravity values to velocity
func apply_gravity(delta: float, accel_modifier: float = 1.0, limit_modifier: float = 1.0) -> void:
	_character_body.velocity.y += _get_gravity() * accel_modifier * delta
	_character_body.velocity.y = min(
		_character_body.velocity.y, Global.PlayerConstants.MAX_FALL_SPEED * limit_modifier
	)

# Pick the right gravity for the job
func _get_gravity() -> float:
	if _character_body.velocity.y > 0.0: return Global.PlayerConstants.FALL_GRAVITY
	return Global.PlayerConstants.JUMP_GRAVITY

func enable_character_body_physics(set_value: bool) -> void:
	monitorable = set_value
	_character_body.set_physics_process.call_deferred(set_value)
	_simulate_physics = set_value
	
