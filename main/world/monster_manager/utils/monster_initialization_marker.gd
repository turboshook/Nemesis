extends Marker2D
class_name MonsterInitializationMarker

@onready var visible_on_screen_notifier_2d: VisibleOnScreenNotifier2D = $VisibleOnScreenNotifier2D

func can_initialize_monster() -> bool:
	return !visible_on_screen_notifier_2d.is_on_screen()
