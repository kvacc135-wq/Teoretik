extends RefCounted

const FIRST_MIDI := 48
const LAST_MIDI := 83
const BASE_DIR := "res://tone/"

var _cache: Dictionary = {}
var _warned: Dictionary = {}

static func filename_for_midi(midi: int) -> String:
	if midi < FIRST_MIDI or midi > LAST_MIDI:
		return ""
	var index = midi - FIRST_MIDI
	var octave = 3 + floori(float(index) / 12.0)
	var note_number = (index % 12) + 1
	return "%d%d.wav" % [octave, note_number]

static func path_for_midi(midi: int) -> String:
	var file_name = filename_for_midi(midi)
	if file_name == "":
		return ""
	return BASE_DIR + file_name

static func resolve_midi(midi: int) -> Dictionary:
	# В tone/ записаны только октавы 3–5 (MIDI 48..83). Ноты выше B5 играем
	# сэмплом на октаву ниже с ускорением ×2, ноты ниже C3 — наоборот.
	var source = midi
	var pitch_scale = 1.0
	while source > LAST_MIDI:
		source -= 12
		pitch_scale *= 2.0
	while source < FIRST_MIDI:
		source += 12
		pitch_scale *= 0.5
	return {"source_midi": source, "pitch_scale": pitch_scale}

func _load_source(source_midi: int) -> AudioStream:
	if _cache.has(source_midi):
		return _cache[source_midi] as AudioStream
	var path = path_for_midi(source_midi)
	if path == "":
		return null
	var stream = null
	if ResourceLoader.exists(path):
		stream = load(path)
	if stream == null:
		if not _warned.has(source_midi):
			_warned[source_midi] = true
			push_warning("Не найден сэмпл для MIDI %d: %s" % [source_midi, path])
		return null
	_cache[source_midi] = stream
	return stream as AudioStream

func get_playback(midi: int) -> Dictionary:
	var resolved = resolve_midi(midi)
	var source_midi = int(resolved["source_midi"])
	var stream = _load_source(source_midi)
	if stream == null:
		return {}
	return {"stream": stream, "pitch_scale": float(resolved["pitch_scale"])}
