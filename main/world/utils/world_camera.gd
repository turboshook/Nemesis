extends Camera2D
class_name WorldCamera

@export var _follow_deadzone: Vector2 = Vector2(28.0, 28.0)

var _follow_target: Node2D

var _freecam: bool = false
var _freecam_pixel_rect_cache: Rect2i

func _process(_delta: float) -> void:
	if _freecam:
		_freecam_update()
		return
	if not _follow_target: return
	global_position.x = clamp(
		global_position.x,
		_follow_target.global_position.x - _follow_deadzone.x,
		_follow_target.global_position.x + _follow_deadzone.x
	)
	global_position.y = clamp(
		global_position.y,
		_follow_target.global_position.y - _follow_deadzone.y,
		_follow_target.global_position.y + _follow_deadzone.y
	)

func set_follow_target(follow_target: Node2D) -> void:
	_follow_target = follow_target

func set_limits_from_pixel_rect(pixel_limit_rect: Rect2i) -> void:
	limit_left = pixel_limit_rect.position.x
	limit_top = pixel_limit_rect.position.y
	limit_right = pixel_limit_rect.end.x
	limit_bottom = pixel_limit_rect.end.y
	_freecam_pixel_rect_cache = pixel_limit_rect
	reset_physics_interpolation()

func toggle_freecam() -> void:
	_freecam = !_freecam
	if not _freecam:
		set_limits_from_pixel_rect(_freecam_pixel_rect_cache)
		return
	limit_left = -10000000
	limit_top = -10000000
	limit_right = 10000000
	limit_bottom = 10000000

func _freecam_update() -> void:
	var move_vector: Vector2 = Vector2(
		Input.get_axis("input_left", "input_right"),
		Input.get_axis("input_up", "input_down")
	).normalized() * 4.0
	global_position += move_vector
