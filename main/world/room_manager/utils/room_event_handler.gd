extends RefCounted
class_name RoomEventHandler

# SPECIFY DEFAULT ROOM BEHAVIOR HERE
# project-specific things noted, rip out function bodies before moving

var _room: Room

func initialize(room: Room) -> void:
	_room = room
	# common behavior
	_on_initialize()

# OVERRIDE ME!
func _on_initialize() -> void:
	# unique behavior
	pass

func handle_enter() -> void:
	# common behavior
	_on_enter()

# OVERRIDE ME! 
func _on_enter() -> void:
	# unique behavior
	pass

func handle_exit() -> void:
	# common behavior
	_on_exit()

# OVERRIDE ME!
func _on_exit() -> void:
	# unique behavior
	pass
