extends Node

const ToneSynth = preload("res://scripts/audio/tone_synth.gd")

var _player: AudioStreamPlayer = null

func _ready() -> void:
	_ensure_player()

func _ensure_player() -> void:
	if _player == null:
		_player = AudioStreamPlayer.new()
		_player.volume_db = -10.0
		add_child(_player)

func _play_events(events: Array, tempo: float) -> void:
	if events.is_empty():
		return
	var stream = ToneSynth.render(events, tempo)
	if stream == null or stream.data.is_empty():
		return
	_ensure_player()
	_player.stop()
	_player.stream = stream
	_player.play()

func play_note(midi: int) -> void:
	_play_events([{"beat": 0.0, "duration": 0.7, "midi": [midi], "part": "note"}], 60.0)

func play_chord(midis: Array) -> void:
	_play_events([{"beat": 0.0, "duration": 1.3, "midi": midis, "part": "chord"}], 60.0)

func play_phrase(events: Array, bpm: float) -> void:
	var tempo = bpm
	if tempo <= 0.0:
		tempo = 90.0
	_play_events(events, tempo)

func stop() -> void:
	if _player != null:
		_player.stop()
