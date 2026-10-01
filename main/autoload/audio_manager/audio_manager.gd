# Translation of the concepts and structure described here: https://www.youtube.com/watch?v=bdsHf08QmZ4
extends Node

@onready var _bgm_stream_player: AudioStreamPlayer = $BGMStreamPlayer
@onready var statue_room_loop: AudioStreamPlayer = $StatueRoomLoop
var _sounds: Dictionary = {}

func _ready() -> void:
	for child: Node in get_children():
		if !(child is SoundQueue) and !(child is SoundPool): continue
		_sounds[child.name] = child

func play_bgm(fade_in_time: float = 0.25) -> void:
	_bgm_stream_player.volume_linear = 0.0
	_bgm_stream_player.play()
	create_tween().tween_property(_bgm_stream_player, "volume_linear", 1.0, fade_in_time)

func stop_bgm(fade_out_time: float = 0.25) -> void:
	if not _bgm_stream_player.is_playing(): return
	var volume_down_tween: Tween = create_tween()
	volume_down_tween.tween_property(_bgm_stream_player, "volume_linear", 0.0, fade_out_time)
	await volume_down_tween.finished

func play_sound(sound_name: String) -> void:
	if not _sounds.has(sound_name): return
	_sounds[sound_name].play()
