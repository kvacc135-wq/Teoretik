extends RefCounted

const Theory = preload("res://scripts/music/theory.gd")
const INITIAL_STEPS := 4

var steps: Array = []

func _init() -> void:
	_reset_steps()

func _empty_step() -> Dictionary:
	return {"chord": -1, "melody": -1}

func _reset_steps() -> void:
	steps = []
	for i in range(INITIAL_STEPS):
		steps.append(_empty_step())

func _valid_step(index: int) -> bool:
	return index >= 0 and index < steps.size()

func step_count() -> int:
	return steps.size()

func add_step() -> int:
	steps.append(_empty_step())
	return steps.size() - 1

func remove_step(index: int) -> void:
	if not _valid_step(index):
		return
	if steps.size() <= 1:
		steps[0] = _empty_step()
		return
	steps.remove_at(index)

func set_chord(index: int, degree: int) -> void:
	if not _valid_step(index):
		return
	if degree < -1 or degree > 6:
		return
	steps[index]["chord"] = degree

func clear_chord(index: int) -> void:
	set_chord(index, -1)

func get_chord_degree(index: int) -> int:
	if not _valid_step(index):
		return -1
	return int(steps[index]["chord"])

func set_melody(index: int, pc: int) -> void:
	if not _valid_step(index):
		return
	if pc < -1 or pc > 11:
		return
	steps[index]["melody"] = pc

func clear_melody(index: int) -> void:
	set_melody(index, -1)

func get_melody(index: int) -> int:
	if not _valid_step(index):
		return -1
	return int(steps[index]["melody"])

func clear() -> void:
	_reset_steps()

func has_content() -> bool:
	for step in steps:
		if int(step["chord"]) >= 0 or int(step["melody"]) >= 0:
			return true
	return false

func get_chord_pcs(index: int, tonic_pc: int, mode_id: String) -> Array:
	if not _valid_step(index):
		return []
	var degree = int(steps[index]["chord"])
	if degree < 0:
		return []
	var triad = Theory.degree_triad(tonic_pc, mode_id, degree)
	return triad["pcs"]

func chord_midis(tonic_pc: int, mode_id: String, degree: int, chord_octave: int = 4, uniform: bool = false) -> Array:
	var triad = Theory.degree_triad(tonic_pc, mode_id, degree)
	var pcs = triad["pcs"]
	if uniform:
		return Theory.window_chord_midis(pcs, chord_octave)
	var root_pc = int(triad["root_pc"])
	var intervals = Theory.pcs_to_intervals(root_pc, pcs)
	var result = []
	var base_midi = Theory.note_midi(root_pc, chord_octave)
	for iv in intervals:
		result.append(base_midi + int(iv))
	return result

func step_chord_midis(index: int, tonic_pc: int, mode_id: String, chord_octave: int = 4, uniform: bool = false) -> Array:
	var degree = get_chord_degree(index)
	if degree < 0:
		return []
	return chord_midis(tonic_pc, mode_id, degree, chord_octave, uniform)

func step_melody_midi(index: int, tonic_pc: int, melody_octave: int = 4) -> int:
	var pc = get_melody(index)
	if pc < 0:
		return -1
	var rel = Theory.wrap12(pc - tonic_pc)
	return Theory.note_midi(tonic_pc, melody_octave) + rel

func to_steps(tonic_pc: int, mode_id: String, chord_octave: int = 4, melody_octave: int = 4, uniform_chords: bool = false) -> Array:
	var result = []
	for i in range(steps.size()):
		result.append({
			"chord_midis": step_chord_midis(i, tonic_pc, mode_id, chord_octave, uniform_chords),
			"melody_midi": step_melody_midi(i, tonic_pc, melody_octave)
		})
	return result
