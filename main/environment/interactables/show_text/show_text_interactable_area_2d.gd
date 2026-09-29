extends InteractableArea2D

@export_multiline() var text: String = ""

func interact() -> void:
	SignalBus.show_text_requested.emit(text)
