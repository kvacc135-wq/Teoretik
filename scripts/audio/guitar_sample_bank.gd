extends RefCounted

const STRING_FOLDERS = ["E2", "A2", "D3", "G3", "B3", "E4"]
const OPEN_MIDI = [40, 45, 50, 55, 59, 64]
const MAX_FRET = 12
const BASE_DIR = "res://tone/guitar/"

var _cache: Dictionary = {}
var _warned: Dictionary = {}

static func filename_for_position(string_index: int, fret: int) -> String:
	if string_index < 0 or string_index >= STRING_FOLDERS.size():
		return ""
	if fret < 0 or fret > MAX_FRET:
		return ""
	if string_index == 0:
		return "E%d.wav" % fret
	return "%d.wav" % fret

static func path_for_position(string_index: int, fret: int) -> String:
	var file_name = filename_for_position(string_index, fret)
	if file_name == "":
		return ""
	return BASE_DIR + str(STRING_FOLDERS[string_index]) + "/" + file_name

static func position_for_midi(midi: int) -> Dictionary:
	for fret in range(0, MAX_FRET + 1):
		for string_index in range(5, -1, -1):
			if int(OPEN_MIDI[string_index]) + fret == midi:
				return {"string_index": string_index, "fret": fret}
	return {}

static func resolve_midi(midi: int) -> Dictionary:
	var exact = position_for_midi(midi)
	if not exact.is_empty():
		return {"string_index": int(exact["string_index"]), "fret": int(exact["fret"]), "pitch_scale": 1.0}
	var highest_midi = int(OPEN_MIDI[5]) + MAX_FRET
	if midi > highest_midi:
		return {"string_index": 5, "fret": MAX_FRET, "pitch_scale": pow(2.0, float(midi - highest_midi) / 12.0)}
	return {"string_index": 0, "fret": 0, "pitch_scale": pow(2.0, float(midi - int(OPEN_MIDI[0])) / 12.0)}

func _load_position(string_index: int, fret: int) -> AudioStream:
	var key = "%d:%d" % [string_index, fret]
	if _cache.has(key):
		return _cache[key] as AudioStream
	var path = path_for_position(string_index, fret)
	if path == "":
		return null
	var stream = null
	if ResourceLoader.exists(path):
		stream = load(path)
	if stream == null:
		if not _warned.has(key):
			_warned[key] = true
			push_warning("Не найден гитарный сэмпл: " + path)
		return null
	_cache[key] = stream
	return stream as AudioStream

func get_by_position(string_index: int, fret: int) -> Dictionary:
	if fret < 0 or fret > MAX_FRET or string_index < 0 or string_index >= STRING_FOLDERS.size():
		return {}
	var stream = _load_position(string_index, fret)
	if stream == null:
		return {}
	return {"stream": stream, "pitch_scale": 1.0}

func get_by_midi(midi: int) -> Dictionary:
	var resolved = resolve_midi(midi)
	var stream = _load_position(int(resolved["string_index"]), int(resolved["fret"]))
	if stream == null:
		return {}
	return {"stream": stream, "pitch_scale": float(resolved["pitch_scale"])}
