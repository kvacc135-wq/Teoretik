extends RefCounted

const Theory = preload("res://scripts/music/theory.gd")

var bars: int = 4
var beats: int = 4
var chords: Array = []
var melody: Array = []

func _init() -> void:
	chords = []
	for i in range(bars):
		chords.append(-1)
	melody = []
	for i in range(bars * beats):
		melody.append(-1)

func in_bounds(bar: int, beat: int = 0) -> bool:
	if bar < 0 or bar >= bars:
		return false
	if beat < 0 or beat >= beats:
		return false
	return true

func set_chord(bar: int, degree: int) -> void:
	if not in_bounds(bar):
		return
	if degree < -1 or degree > 6:
		return
	chords[bar] = degree

func clear_chord(bar: int) -> void:
	if in_bounds(bar):
		chords[bar] = -1

func get_chord_degree(bar: int) -> int:
	if not in_bounds(bar):
		return -1
	return int(chords[bar])

func set_melody(bar: int, beat: int, pc: int) -> void:
	if not in_bounds(bar, beat):
		return
	if pc < -1 or pc > 11:
		return
	melody[bar * beats + beat] = pc

func clear_melody(bar: int, beat: int) -> void:
	if in_bounds(bar, beat):
		melody[bar * beats + beat] = -1

func get_melody(bar: int, beat: int) -> int:
	if not in_bounds(bar, beat):
		return -1
	return int(melody[bar * beats + beat])

func clear() -> void:
	for i in range(bars):
		chords[i] = -1
	for i in range(bars * beats):
		melody[i] = -1

func has_content() -> bool:
	for degree in chords:
		if int(degree) >= 0:
			return true
	for pc in melody:
		if int(pc) >= 0:
			return true
	return false

func get_chord_pcs(bar: int, tonic_pc: int, mode_id: String) -> Array:
	if not in_bounds(bar):
		return []
	var degree = int(chords[bar])
	if degree < 0:
		return []
	var triad = Theory.degree_triad(tonic_pc, mode_id, degree)
	return triad["pcs"]

func chord_midis(tonic_pc: int, mode_id: String, degree: int) -> Array:
	var triad = Theory.degree_triad(tonic_pc, mode_id, degree)
	var root_pc = int(triad["root_pc"])
	var pcs = triad["pcs"]
	var intervals = Theory.pcs_to_intervals(root_pc, pcs)
	var result = []
	for iv in intervals:
		result.append(48 + root_pc + int(iv))
	return result

func to_events(tonic_pc: int, mode_id: String) -> Array:
	var events = []
	for bar in range(bars):
		var degree = int(chords[bar])
		if degree >= 0:
			events.append({
				"beat": float(bar * beats),
				"duration": float(beats),
				"midi": chord_midis(tonic_pc, mode_id, degree),
				"part": "chord"
			})
		for beat in range(beats):
			var pc = int(melody[bar * beats + beat])
			if pc >= 0:
				var rel = Theory.wrap12(pc - tonic_pc)
				events.append({
					"beat": float(bar * beats + beat),
					"duration": 1.0,
					"midi": [60 + tonic_pc + rel],
					"part": "melody"
				})
	return events
