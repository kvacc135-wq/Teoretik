extends RefCounted

# Индексы 0..5 соответствуют струнам 6,5,4,3,2,1 (низкая E -> высокая e).
const OPEN_MIDI = [40, 45, 50, 55, 59, 64]
const OPEN_PC = [4, 9, 2, 7, 11, 4]
const MAX_FRET = 12

const CURATED_SHAPES = {
	"major:0": [-1, 3, 2, 0, 1, 0],
	"major:2": [-1, -1, 0, 2, 3, 2],
	"major:7": [3, 2, 0, 0, 0, 3],
	"minor:2": [-1, -1, 0, 2, 3, 1],
	"minor:7": [3, 1, 0, 0, 3, 3]
}

static func _max_fret(shape: Array) -> int:
	var best = 0
	for value in shape:
		if int(value) > best:
			best = int(value)
	return best

static func _sum_frets(shape: Array) -> int:
	var total = 0
	for value in shape:
		if int(value) >= 0:
			total += int(value)
	return total

static func _curated_for(root_pc: int, quality_id: String) -> Array:
	var key = "%s:%d" % [quality_id, root_pc]
	if CURATED_SHAPES.has(key):
		return CURATED_SHAPES[key]
	return []

static func _pick_best(candidates: Array) -> Array:
	var best: Array = []
	var best_max = 999
	var best_curated = false
	var best_preferred = 999
	var best_sum = 999
	for candidate in candidates:
		var shape: Array = candidate["shape"]
		var max_fret = _max_fret(shape)
		var curated = bool(candidate["curated"])
		var preferred = int(candidate["preferred"])
		var sum_frets = _sum_frets(shape)
		var better = false
		if best.is_empty():
			better = true
		elif max_fret < best_max:
			better = true
		elif max_fret == best_max:
			if curated != best_curated:
				better = curated
			elif preferred != best_preferred:
				better = preferred < best_preferred
			elif sum_frets < best_sum:
				better = true
		if better:
			best = shape
			best_max = max_fret
			best_curated = curated
			best_preferred = preferred
			best_sum = sum_frets
	if best.is_empty():
		return []
	return best.duplicate()

static func _dim_fingering(root_pc: int) -> Array:
	var targets = [root_pc, posmod(root_pc + 3, 12), posmod(root_pc + 6, 12)]
	var permutations = [[0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]]
	var groups = [[0, 1, 2], [1, 2, 3], [2, 3, 4], [3, 4, 5]]
	var candidates = []
	for group_index in range(groups.size()):
		var group = groups[group_index]
		for perm in permutations:
			var shape = [-1, -1, -1, -1, -1, -1]
			for j in range(3):
				var string_index = int(group[j])
				var target_pc = int(targets[int(perm[j])])
				shape[string_index] = posmod(target_pc - int(OPEN_PC[string_index]), 12)
			candidates.append({"shape": shape, "group": group_index, "sum": _sum_frets(shape)})
	var best: Array = []
	var best_max = 999
	var best_sum = 999
	var best_group = 999
	for candidate in candidates:
		var shape: Array = candidate["shape"]
		var max_fret = _max_fret(shape)
		var sum_frets = int(candidate["sum"])
		var group_index = int(candidate["group"])
		var better = false
		if best.is_empty():
			better = true
		elif max_fret < best_max:
			better = true
		elif max_fret == best_max:
			if sum_frets < best_sum:
				better = true
			elif sum_frets == best_sum and group_index < best_group:
				better = true
		if better:
			best = shape
			best_max = max_fret
			best_sum = sum_frets
			best_group = group_index
	if best.is_empty():
		return []
	return best.duplicate()

static func fingering(root_pc: int, quality_id: String) -> Array:
	var pc = posmod(root_pc, 12)
	if quality_id == "dim":
		return _dim_fingering(pc)
	if quality_id != "major" and quality_id != "minor":
		return []
	var candidates = []
	var curated = _curated_for(pc, quality_id)
	if not curated.is_empty():
		candidates.append({"shape": curated, "curated": true, "preferred": 0})
	var f_e = posmod(pc - 4, 12)
	var f_a = posmod(pc - 9, 12)
	if quality_id == "major":
		candidates.append({"shape": [f_e, f_e + 2, f_e + 2, f_e + 1, f_e, f_e], "curated": false, "preferred": 1})
		candidates.append({"shape": [-1, f_a, f_a + 2, f_a + 2, f_a + 2, f_a], "curated": false, "preferred": 2})
	else:
		candidates.append({"shape": [f_e, f_e + 2, f_e + 2, f_e, f_e, f_e], "curated": false, "preferred": 1})
		candidates.append({"shape": [-1, f_a, f_a + 2, f_a + 2, f_a + 1, f_a], "curated": false, "preferred": 2})
	return _pick_best(candidates)

static func melody_position(midi: int) -> Dictionary:
	# Струны нумеруются 1..6 сверху вниз: 1 = высокая e, 6 = низкая E.
	for fret in range(0, MAX_FRET + 1):
		for line in range(0, 6):
			var open_midi = int(OPEN_MIDI[5 - line])
			if open_midi + fret == midi:
				return {"string": line + 1, "fret": fret}
	return {}
