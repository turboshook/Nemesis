extends Node

var _events: Dictionary = {"test_event": true}

signal event_activated(event_key: String)

func register_event(event_key: String) -> void:
	_events[event_key] = false

func activate_event(event_key: String) -> void:
	if not _event_registered(event_key):
		register_event(event_key)
	_events[event_key] = true
	event_activated.emit(event_key)

func is_event_activated(event_key: String) -> bool:
	if not _event_registered(event_key):
		register_event(event_key)
		return false
	return _events[event_key]

func _event_registered(event_key: String) -> bool:
	return _events.has(event_key)

func clear_events() -> void:
	_events = {}
