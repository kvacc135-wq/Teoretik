extends Node

const SampleBank = preload("res://scripts/audio/sample_bank.gd")
const GuitarSampleBank = preload("res://scripts/audio/guitar_sample_bank.gd")

signal playback_finished

const STEP_SECONDS := 2.5
const FADE_SEC := 0.15
const MAX_PLAYERS := 24
const CHORD_VOLUME_DB := -12.0
const MELODY_VOLUME_DB := -8.0
const PREVIEW_NOTE_DB := -6.0
const GUITAR_CHORD_VOLUME_DB := -15.0
const GUITAR_MELODY_VOLUME_DB := -7.0
const GUITAR_PREVIEW_DB := -7.0

var _bank = SampleBank.new()
var _guitar_bank = GuitarSampleBank.new()
var _pool: Array = []
var _voices: Array = []
var _seq_steps: Array = []
var _seq_index: int = -1
var _seq_timer: float = 0.0
var _seq_running: bool = false
var _seq_loop: bool = true
var _seq_mode: String = "midi"
var _seq_source: String = "bass"
var _seq_note_delay_sec: float = 0.0
var _current_step_players: Array = []
var _active_notified: bool = false

func _process(delta: float) -> void:
	_update_voices(delta)
	_update_sequence(delta)
	if _active_notified and _voices.is_empty() and not _seq_running:
		_active_notified = false
		playback_finished.emit()

func _find_voice(player: AudioStreamPlayer) -> Dictionary:
	for voice in _voices:
		if voice["player"] == player:
			return voice
	return {}

func _remove_voice(player: AudioStreamPlayer) -> void:
	for i in range(_voices.size() - 1, -1, -1):
		if _voices[i]["player"] == player:
			_voices.remove_at(i)

func _acquire_player() -> AudioStreamPlayer:
	for p in _pool:
		if not p.playing and _find_voice(p).is_empty():
			return p
	if _pool.size() < MAX_PLAYERS:
		var new_player = AudioStreamPlayer.new()
		add_child(new_player)
		_pool.append(new_player)
		return new_player
	if _voices.size() > 0:
		var oldest_player: AudioStreamPlayer = _voices[0]["player"]
		oldest_player.stop()
		oldest_player.stream = null
		_remove_voice(oldest_player)
		return oldest_player
	var fallback_player: AudioStreamPlayer = _pool[0]
	fallback_player.stop()
	fallback_player.stream = null
	return fallback_player

func _trigger_playback(playback: Dictionary, volume_db: float, delay_sec: float = 0.0) -> AudioStreamPlayer:
	if playback.is_empty():
		return null
	var stream = playback.get("stream") as AudioStream
	if stream == null:
		return null
	var player = _acquire_player()
	player.stop()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = float(playback.get("pitch_scale", 1.0))
	var delay_left = maxf(delay_sec, 0.0)
	var started_now = delay_left <= 0.0
	if started_now:
		player.play()
	_voices.append({
		"player": player,
		"base_db": volume_db,
		"fade_left": 0.0,
		"fade_total": 0.0,
		"fading": false,
		"delay_left": delay_left,
		"started": started_now
	})
	return player

func _trigger_midi(midi: int, volume_db: float, source: String, delay_sec: float = 0.0) -> AudioStreamPlayer:
	var playback = {}
	if source == "guitar":
		playback = _guitar_bank.get_by_midi(midi)
	else:
		playback = _bank.get_playback(midi)
	return _trigger_playback(playback, volume_db, delay_sec)

func _trigger_guitar_position(string_index: int, fret: int, volume_db: float, delay_sec: float = 0.0) -> AudioStreamPlayer:
	return _trigger_playback(_guitar_bank.get_by_position(string_index, fret), volume_db, delay_sec)

func _fade_players(players: Array) -> void:
	if players.is_empty():
		return
	for i in range(_voices.size()):
		if _voices[i]["player"] in players and not bool(_voices[i]["fading"]):
			_voices[i]["fading"] = true
			_voices[i]["fade_left"] = FADE_SEC
			_voices[i]["fade_total"] = FADE_SEC

func _update_voices(delta: float) -> void:
	for i in range(_voices.size() - 1, -1, -1):
		var voice = _voices[i]
		var player: AudioStreamPlayer = voice["player"]
		if not bool(voice.get("started", true)):
			voice["delay_left"] = float(voice.get("delay_left", 0.0)) - delta
			if float(voice["delay_left"]) <= 0.0:
				player.play()
				voice["started"] = true
			continue
		if bool(voice["fading"]):
			voice["fade_left"] = float(voice["fade_left"]) - delta
			if float(voice["fade_left"]) <= 0.0:
				player.stop()
				player.stream = null
				_voices.remove_at(i)
			else:
				var ratio = float(voice["fade_left"]) / maxf(0.001, float(voice["fade_total"]))
				var linear_gain = db_to_linear(float(voice["base_db"])) * clampf(ratio, 0.0, 1.0)
				player.volume_db = linear_to_db(maxf(linear_gain, 0.0001))
		elif not player.playing:
			_voices.remove_at(i)

func _start_step(step_index: int) -> Array:
	var started = []
	if step_index < 0 or step_index >= _seq_steps.size():
		return started
	var step = _seq_steps[step_index]
	if _seq_mode == "tab":
		if step.has("chord_notes"):
			var ordered_notes = step["chord_notes"].duplicate()
			ordered_notes.sort_custom(func(a, b): return int(a["string_index"]) < int(b["string_index"]))
			var note_order = 0
			for note in ordered_notes:
				var note_delay = float(note_order) * _seq_note_delay_sec
				var tab_note_player = _trigger_guitar_position(int(note["string_index"]), int(note["fret"]), GUITAR_CHORD_VOLUME_DB, note_delay)
				if tab_note_player != null:
					started.append(tab_note_player)
					note_order += 1
		if step.has("melody_note"):
			var melody: Dictionary = step["melody_note"]
			if not melody.is_empty():
				var tab_melody_player = _trigger_guitar_position(int(melody["string_index"]), int(melody["fret"]), GUITAR_MELODY_VOLUME_DB)
				if tab_melody_player != null:
					started.append(tab_melody_player)
		return started

	var chord_volume = GUITAR_CHORD_VOLUME_DB if _seq_source == "guitar" else CHORD_VOLUME_DB
	var melody_volume = GUITAR_MELODY_VOLUME_DB if _seq_source == "guitar" else MELODY_VOLUME_DB
	if step.has("chord_midis"):
		var ordered_midis = step["chord_midis"].duplicate()
		ordered_midis.sort()
		var chord_order = 0
		for midi in ordered_midis:
			var chord_delay = float(chord_order) * _seq_note_delay_sec
			var chord_player = _trigger_midi(int(midi), chord_volume, _seq_source, chord_delay)
			if chord_player != null:
				started.append(chord_player)
				chord_order += 1
	if step.has("melody_midi") and int(step["melody_midi"]) >= 0:
		var melody_player = _trigger_midi(int(step["melody_midi"]), melody_volume, _seq_source)
		if melody_player != null:
			started.append(melody_player)
	return started

func _update_sequence(delta: float) -> void:
	if not _seq_running:
		return
	_seq_timer += delta
	while _seq_running and _seq_timer >= STEP_SECONDS:
		_seq_timer -= STEP_SECONDS
		if _seq_index + 1 < _seq_steps.size():
			_fade_players(_current_step_players)
			_seq_index += 1
			_current_step_players = _start_step(_seq_index)
		elif _seq_loop:
			_fade_players(_current_step_players)
			_seq_index = 0
			_current_step_players = _start_step(0)
		else:
			_seq_running = false
			_current_step_players = []

func _stop_all_voices() -> void:
	for voice in _voices:
		var player: AudioStreamPlayer = voice["player"]
		player.stop()
		player.stream = null
	_voices.clear()
	_current_step_players = []

func play_note(midi: int, source: String = "bass") -> void:
	stop()
	var volume = GUITAR_PREVIEW_DB if source == "guitar" else PREVIEW_NOTE_DB
	var player = _trigger_midi(midi, volume, source)
	if player != null:
		_active_notified = true

func play_chord(midis: Array, source: String = "bass", note_delay_ms: float = 0.0) -> void:
	stop()
	var started = false
	var volume = GUITAR_CHORD_VOLUME_DB if source == "guitar" else CHORD_VOLUME_DB
	var ordered_midis = midis.duplicate()
	ordered_midis.sort()
	var delay_sec = maxf(note_delay_ms, 0.0) / 1000.0
	var order = 0
	for midi in ordered_midis:
		var player = _trigger_midi(int(midi), volume, source, float(order) * delay_sec)
		if player != null:
			started = true
			order += 1
	if started:
		_active_notified = true

func play_steps(steps: Array, loop_enabled: bool = true, source: String = "bass", note_delay_ms: float = 0.0) -> void:
	stop()
	if steps.is_empty():
		return
	_seq_mode = "midi"
	_seq_source = "guitar" if source == "guitar" else "bass"
	_seq_note_delay_sec = maxf(note_delay_ms, 0.0) / 1000.0
	_seq_steps = steps.duplicate()
	_seq_loop = loop_enabled
	_seq_index = 0
	_seq_timer = 0.0
	_seq_running = true
	_active_notified = true
	_current_step_players = _start_step(0)

func play_tab_steps(steps: Array, loop_enabled: bool = false, note_delay_ms: float = 0.0) -> void:
	stop()
	if steps.is_empty():
		return
	_seq_mode = "tab"
	_seq_source = "guitar"
	_seq_note_delay_sec = maxf(note_delay_ms, 0.0) / 1000.0
	_seq_steps = steps.duplicate()
	_seq_loop = loop_enabled
	_seq_index = 0
	_seq_timer = 0.0
	_seq_running = true
	_active_notified = true
	_current_step_players = _start_step(0)

func set_loop(enabled: bool) -> void:
	_seq_loop = enabled

func stop() -> void:
	_seq_running = false
	_seq_steps = []
	_seq_index = -1
	_seq_timer = 0.0
	_seq_note_delay_sec = 0.0
	_current_step_players = []
	_active_notified = false
	_stop_all_voices()
