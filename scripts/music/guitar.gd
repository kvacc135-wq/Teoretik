extends RefCounted

const Theory = preload("res://scripts/music/theory.gd")
const MusicData = preload("res://scripts/music/music_data.gd")

# Индексы 0..5 соответствуют струнам 6,5,4,3,2,1 (низкая E -> высокая e).
const OPEN_MIDI = [40, 45, 50, 55, 59, 64]
const OPEN_PC = [4, 9, 2, 7, 11, 4]
const MAX_FRET = 12
const SHAPE_SPAN_LIMIT = 4
const MIN_SOUNDING_STRINGS = 3
const MAX_SHAPES_PER_CHORD = 24
const SHAPE_BUCKET_LIMIT = 5
const SHAPE_BUCKET_SIZE = 3.0

const SHAPE_REGISTER_LOW = 5.0
const SHAPE_REGISTER_HIGH = 6.0
const SHAPE_REGISTER_WEIGHT = 3.0
const SHAPE_OPEN_BONUS = 0.4
const SHAPE_COMPACT_WEIGHT = 0.1
const SHAPE_MUTED_WEIGHT = 0.2
const SHAPE_HIGH_CENTER_BIAS = 0.25
const SHAPE_MOVE_CENTER_WEIGHT = 1.0
const SHAPE_MOVE_MIN_WEIGHT = 0.5
const SHAPE_MOVE_STRING_WEIGHT = 0.08
const SHAPE_MOVE_JUMP_THRESHOLD = 5.0
const SHAPE_MOVE_JUMP_WEIGHT = 4.0

static var _shape_info_cache: Dictionary = {}

const CURATED_SHAPES = {
	"major:0": [-1, 3, 2, 0, 1, 0],
	"major:2": [-1, -1, 0, 2, 3, 2],
	"major:4": [0, 2, 2, 1, 0, 0],
	"major:7": [3, 2, 0, 0, 0, 3],
	"major:9": [-1, 0, 2, 2, 2, 0],
	"minor:2": [-1, -1, 0, 2, 3, 1],
	"minor:4": [0, 2, 2, 0, 0, 0],
	"minor:7": [3, 1, 0, 0, 3, 3],
	"minor:9": [-1, 0, 2, 2, 1, 0]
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
		var other_infos = shapes_for(pc, quality_id)
		if not other_infos.is_empty():
			return (other_infos[0]["shape"] as Array).duplicate()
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
		candidates.append({"shape": [-1, f_a, f_a + 2, f_a + 2, f_a + 1, f_a], "curated": false, "preferred": 2})
	var best = _pick_best(candidates)
	if not best.is_empty():
		return best
	var infos = shapes_for(pc, quality_id)
	if not infos.is_empty():
		var fallback_shape: Array = infos[0]["shape"]
		return fallback_shape.duplicate()
	return []

static func melody_position(midi: int) -> Dictionary:
	# Струны нумеруются 1..6 сверху вниз: 1 = высокая e, 6 = низкая E.
	for fret in range(0, MAX_FRET + 1):
		for line in range(0, 6):
			var open_midi = int(OPEN_MIDI[5 - line])
			if open_midi + fret == midi:
				return {"string": line + 1, "fret": fret}
	return {}

# --- Каталог аппликатур и выбор формы ---

static func shape_key(shape: Array) -> String:
	var parts = []
	for value in shape:
		parts.append(str(int(value)))
	return ":".join(parts)

static func shape_label(shape: Array) -> String:
	var parts = []
	for value in shape:
		var fret = int(value)
		parts.append("x" if fret < 0 else str(fret))
	return "-".join(parts)

static func _shape_info(shape: Array) -> Dictionary:
	var sounding = 0
	var open_count = 0
	var min_positive = 99
	var max_fret = 0
	var sum_frets = 0
	var fretted_count = 0
	for value in shape:
		var fret = int(value)
		if fret < 0:
			continue
		sounding += 1
		if fret == 0:
			open_count += 1
			continue
		fretted_count += 1
		sum_frets += fret
		min_positive = fret if min_positive == 99 else mini(min_positive, fret)
		max_fret = maxi(max_fret, fret)
	if min_positive == 99:
		min_positive = 0
	var center = 0.0
	if fretted_count > 0:
		center = float(sum_frets) / float(fretted_count)
	return {
		"shape": shape.duplicate(),
		"key": shape_key(shape),
		"label": shape_label(shape),
		"sounding": sounding,
		"open_count": open_count,
		"min_positive": min_positive,
		"max_fret": max_fret,
		"span": max_fret - min_positive if min_positive > 0 else 0,
		"center": center
	}

static func _shape_covers_chord(shape: Array, chord_pcs: Array) -> bool:
	var sounding = 0
	var open_count = 0
	var max_fret = 0
	var present = {}
	for string_index in range(6):
		var fret = int(shape[string_index])
		if fret < 0:
			continue
		sounding += 1
		if fret == 0:
			open_count += 1
		max_fret = maxi(max_fret, fret)
		var pc = posmod(int(OPEN_PC[string_index]) + fret, 12)
		if not (pc in chord_pcs):
			return false
		present[pc] = true
	if sounding < MIN_SOUNDING_STRINGS:
		return false
	if open_count > 0 and max_fret > 5:
		return false
	for pc in chord_pcs:
		if not present.has(int(pc)):
			return false
	return true

static func _collect_shapes_rec(string_index: int, shape: Array, options: Array, chord_pcs: Array, results: Array, sounding: int, min_positive: int, max_fret: int, span_limit: int) -> void:
	if sounding + (6 - string_index) < MIN_SOUNDING_STRINGS:
		return
	if string_index >= 6:
		if _shape_covers_chord(shape, chord_pcs):
			results.append(shape.duplicate())
		return
	for value in options[string_index]:
		var fret = int(value)
		var next_sounding = sounding
		var next_min = min_positive
		var next_max = max_fret
		if fret >= 0:
			next_sounding += 1
		if fret > 0:
			if next_min == 99:
				next_min = fret
			else:
				next_min = mini(next_min, fret)
			next_max = maxi(next_max, fret)
			if next_max - next_min > span_limit:
				continue
		shape[string_index] = fret
		_collect_shapes_rec(string_index + 1, shape, options, chord_pcs, results, next_sounding, next_min, next_max, span_limit)
	shape[string_index] = -1

static func _info_before_preference(a: Dictionary, b: Dictionary) -> bool:
	var a_sounding = int(a["sounding"])
	var b_sounding = int(b["sounding"])
	if a_sounding != b_sounding:
		return a_sounding > b_sounding
	var a_open = int(a["open_count"])
	var b_open = int(b["open_count"])
	if a_open != b_open:
		return a_open > b_open
	var a_span = int(a["span"])
	var b_span = int(b["span"])
	if a_span != b_span:
		return a_span < b_span
	var a_max = int(a["max_fret"])
	var b_max = int(b["max_fret"])
	if a_max != b_max:
		return a_max < b_max
	var a_center = float(a["center"])
	var b_center = float(b["center"])
	if absf(a_center - b_center) > 0.0001:
		return a_center < b_center
	return str(a["key"]) < str(b["key"])

static func _info_before_position(a: Dictionary, b: Dictionary) -> bool:
	var a_center = float(a["center"])
	var b_center = float(b["center"])
	if absf(a_center - b_center) > 0.0001:
		return a_center < b_center
	var a_min = int(a["min_positive"])
	var b_min = int(b["min_positive"])
	if a_min != b_min:
		return a_min < b_min
	var a_max = int(a["max_fret"])
	var b_max = int(b["max_fret"])
	if a_max != b_max:
		return a_max < b_max
	return str(a["key"]) < str(b["key"])

static func _sort_infos(infos: Array, by_preference: bool) -> void:
	if by_preference:
		infos.sort_custom(func(a, b): return _info_before_preference(a, b))
	else:
		infos.sort_custom(func(a, b): return _info_before_position(a, b))

static func _build_shape_catalog(root_pc: int, quality_id: String) -> Array:
	var chord_pcs = Theory.chord_pcs(root_pc, quality_id)
	if chord_pcs.is_empty():
		return []
	var options = []
	for string_index in range(6):
		var string_options = [-1]
		for fret in range(0, MAX_FRET + 1):
			if posmod(int(OPEN_PC[string_index]) + fret, 12) in chord_pcs:
				string_options.append(fret)
		options.append(string_options)
	var raw_shapes = []
	var shape = [-1, -1, -1, -1, -1, -1]
	_collect_shapes_rec(0, shape, options, chord_pcs, raw_shapes, 0, 99, 0, SHAPE_SPAN_LIMIT)
	if raw_shapes.is_empty():
		shape = [-1, -1, -1, -1, -1, -1]
		_collect_shapes_rec(0, shape, options, chord_pcs, raw_shapes, 0, 99, 0, MAX_FRET)
	if raw_shapes.is_empty():
		return []
	var infos = []
	var seen = {}
	for raw_shape in raw_shapes:
		var key = shape_key(raw_shape)
		if seen.has(key):
			continue
		seen[key] = true
		var info = _shape_info(raw_shape)
		if _shape_covers_chord(info["shape"], chord_pcs):
			infos.append(info)
	var buckets = [[], [], [], []]
	for info in infos:
		var bucket_index = clampi(int(floor(float(info["center"]) / SHAPE_BUCKET_SIZE)), 0, 3)
		buckets[bucket_index].append(info)
	for bucket_content in buckets:
		_sort_infos(bucket_content, true)
	var selected = []
	var selected_keys = {}
	for bucket_content in buckets:
		var taken = 0
		for info in bucket_content:
			if taken >= SHAPE_BUCKET_LIMIT:
				break
			if selected_keys.has(info["key"]):
				continue
			selected.append(info)
			selected_keys[info["key"]] = true
			taken += 1
	var all_sorted = infos.duplicate()
	_sort_infos(all_sorted, true)
	for info in all_sorted:
		if selected.size() >= MAX_SHAPES_PER_CHORD:
			break
		if selected_keys.has(info["key"]):
			continue
		selected.append(info)
		selected_keys[info["key"]] = true
	var legacy_shapes = []
	var curated = _curated_for(root_pc, quality_id)
	if not curated.is_empty():
		legacy_shapes.append(curated)
	if quality_id == "dim":
		var legacy_dim = _dim_fingering(root_pc)
		if not legacy_dim.is_empty():
			legacy_shapes.append(legacy_dim)
	for legacy_shape in legacy_shapes:
		var legacy_key = shape_key(legacy_shape)
		if selected_keys.has(legacy_key) or not _shape_covers_chord(legacy_shape, chord_pcs):
			continue
		var legacy_info = _shape_info(legacy_shape)
		selected.append(legacy_info)
		selected_keys[legacy_key] = true
	_sort_infos(selected, false)
	return selected

static func shapes_for(root_pc: int, quality_id: String) -> Array:
	var pc = posmod(root_pc, 12)
	if not MusicData.has_chord(quality_id):
		return []
	var cache_key = "%s:%d" % [quality_id, pc]
	if _shape_info_cache.has(cache_key):
		return _shape_info_cache[cache_key]
	var catalog = _build_shape_catalog(pc, quality_id)
	_shape_info_cache[cache_key] = catalog
	return catalog

static func _base_shape_cost(info: Dictionary, mode: String) -> float:
	var center = float(info["center"])
	var max_fret = int(info["max_fret"])
	var cost = SHAPE_COMPACT_WEIGHT * float(info["span"]) + SHAPE_MUTED_WEIGHT * float(6 - int(info["sounding"]))
	if mode == "low":
		cost += maxf(0.0, center - SHAPE_REGISTER_LOW) * SHAPE_REGISTER_WEIGHT
		if max_fret <= 4:
			cost -= SHAPE_OPEN_BONUS * float(info["open_count"])
	elif mode == "high":
		cost += maxf(0.0, SHAPE_REGISTER_HIGH - center) * SHAPE_REGISTER_WEIGHT
		cost -= SHAPE_HIGH_CENTER_BIAS * center
	else:
		if max_fret <= 4:
			cost -= SHAPE_OPEN_BONUS * float(info["open_count"])
	return cost

static func _move_shape_cost(prev_info: Dictionary, cur_info: Dictionary) -> float:
	var center_delta = absf(float(cur_info["center"]) - float(prev_info["center"]))
	var min_delta = absf(float(cur_info["min_positive"]) - float(prev_info["min_positive"]))
	var cost = center_delta * SHAPE_MOVE_CENTER_WEIGHT + min_delta * SHAPE_MOVE_MIN_WEIGHT
	var prev_shape = prev_info["shape"]
	var cur_shape = cur_info["shape"]
	for string_index in range(6):
		var prev_fret = int(prev_shape[string_index])
		var cur_fret = int(cur_shape[string_index])
		if prev_fret >= 0 and cur_fret >= 0:
			cost += SHAPE_MOVE_STRING_WEIGHT * float(absi(prev_fret - cur_fret))
	if center_delta > SHAPE_MOVE_JUMP_THRESHOLD:
		cost += SHAPE_MOVE_JUMP_WEIGHT * (center_delta - SHAPE_MOVE_JUMP_THRESHOLD)
	return cost

static func _manual_shape_from(value) -> Array:
	if value is Array:
		var direct_shape: Array = value
		return direct_shape
	if value is Dictionary and value.has("shape"):
		var dict_shape: Array = value["shape"]
		return dict_shape
	return []

static func choose_shapes(chord_steps: Array, mode: String = "auto", manual: Dictionary = {}) -> Array:
	var result = []
	result.resize(chord_steps.size())
	for i in range(result.size()):
		result[i] = {}
	var chord_indices = []
	var candidate_lists = []
	var costs = []
	var back_refs = []
	for step_index in range(chord_steps.size()):
		var step = chord_steps[step_index]
		if not (step is Dictionary) or step.is_empty():
			continue
		if not step.has("root_pc") or not step.has("quality_id"):
			continue
		var infos = shapes_for(int(step["root_pc"]), str(step["quality_id"]))
		if infos.is_empty():
			continue
		var candidates = infos
		if manual.has(step_index):
			var manual_shape = _manual_shape_from(manual[step_index])
			var manual_key = shape_key(manual_shape)
			for info in infos:
				if str(info["key"]) == manual_key:
					candidates = [info]
					break
		chord_indices.append(step_index)
		candidate_lists.append(candidates)
		var stage_costs = []
		var stage_backs = []
		for candidate_index in range(candidates.size()):
			var cur_info = candidates[candidate_index]
			var base = _base_shape_cost(cur_info, mode)
			if costs.is_empty():
				stage_costs.append(base)
				stage_backs.append(-1)
				continue
			var best_cost = 999999.0
			var best_back = 0
			var prev_candidates = candidate_lists[candidate_lists.size() - 2]
			var prev_costs = costs[costs.size() - 1]
			for prev_index in range(prev_candidates.size()):
				var total = float(prev_costs[prev_index]) + _move_shape_cost(prev_candidates[prev_index], cur_info) + base
				if total < best_cost - 0.000001:
					best_cost = total
					best_back = prev_index
			stage_costs.append(best_cost)
			stage_backs.append(best_back)
		costs.append(stage_costs)
		back_refs.append(stage_backs)
	if chord_indices.is_empty():
		return result
	var last_costs = costs[costs.size() - 1]
	var chosen_index = 0
	for i in range(1, last_costs.size()):
		if float(last_costs[i]) < float(last_costs[chosen_index]) - 0.000001:
			chosen_index = i
	for stage in range(chord_indices.size() - 1, -1, -1):
		var step_index = int(chord_indices[stage])
		var chosen_list = candidate_lists[stage]
		result[step_index] = chosen_list[chosen_index]
		if stage > 0:
			chosen_index = int(back_refs[stage][chosen_index])
	return result
