extends RefCounted

const MusicData = preload("res://scripts/music/music_data.gd")
const ROMANS = ["I", "II", "III", "IV", "V", "VI", "VII"]

static func wrap12(value: int) -> int:
	return ((value % 12) + 12) % 12

static func short_name(pc: int, flat: bool = false) -> String:
	var p = wrap12(pc)
	if flat:
		return MusicData.FLAT_NAMES[p]
	return MusicData.SHARP_NAMES[p]

static func ru_name(pc: int, flat: bool = false) -> String:
	var p = wrap12(pc)
	if flat:
		return MusicData.RU_FLAT[p]
	return MusicData.RU_SHARP[p]

static func note_label(pc: int, flat: bool = false) -> String:
	return "%s (%s)" % [ru_name(pc, flat), short_name(pc, flat)]

static func chord_pcs(root_pc: int, chord_id: String) -> Array:
	var chord = MusicData.chord_by_id(chord_id)
	var result = []
	for iv in chord["intervals"]:
		result.append(wrap12(root_pc + int(iv)))
	return result

static func scale_pcs(tonic_pc: int, mode_id: String) -> Array:
	var mode = MusicData.mode_by_id(mode_id)
	var result = []
	for iv in mode["intervals"]:
		result.append(wrap12(tonic_pc + int(iv)))
	return result

static func chord_symbol(root_pc: int, chord_id: String, flat: bool = false) -> String:
	var chord = MusicData.chord_by_id(chord_id)
	return short_name(root_pc, flat) + str(chord["symbol"])

static func chord_symbol_from_type(root_pc: int, chord_type: Dictionary, flat: bool = false) -> String:
	if str(chord_type.get("id", "")) == "":
		return short_name(root_pc, flat) + "?"
	return short_name(root_pc, flat) + str(chord_type.get("symbol", ""))

static func mode_full_title(mode_id: String) -> String:
	var mode = MusicData.mode_by_id(mode_id)
	var title = str(mode["name"])
	if str(mode["alias"]) != "":
		title += " (%s)" % str(mode["alias"])
	return title

static func mode_label(tonic_pc: int, mode_id: String, flat: bool = false) -> String:
	var mode = MusicData.mode_by_id(mode_id)
	return "%s, %s" % [note_label(tonic_pc, flat), str(mode["short"])]

static func degree_roman(degree: int) -> String:
	if degree < 0 or degree >= ROMANS.size():
		return "?"
	return ROMANS[degree]

static func mode_diff_from_ionian(mode_id: String) -> Array:
	var mode = MusicData.mode_by_id(mode_id)
	var ionian = MusicData.mode_by_id("ionian")
	var result = []
	for i in range(7):
		var diff = int(mode["intervals"][i]) - int(ionian["intervals"][i])
		if diff == 0:
			continue
		var prefix = "#"
		if diff < 0:
			prefix = "b"
			diff = -diff
		if diff == 1:
			result.append("%s%d" % [prefix, i + 1])
		else:
			result.append("%s%d" % [prefix, i + 1])
	return result

static func mode_diff_text(mode_id: String) -> String:
	var diffs = mode_diff_from_ionian(mode_id)
	if diffs.is_empty():
		return "базовая формула, совпадает с ионийским"
	return "отличия от ионийского: " + ", ".join(diffs)

static func mode_diff_details(tonic_pc: int, mode_id: String, flat: bool = false) -> String:
	var mode = MusicData.mode_by_id(mode_id)
	var ionian = MusicData.mode_by_id("ionian")
	var details = []
	for i in range(7):
		var diff = int(mode["intervals"][i]) - int(ionian["intervals"][i])
		if diff == 0:
			continue
		var prefix = "b"
		if diff > 0:
			prefix = "#"
		var old_pc = wrap12(tonic_pc + int(ionian["intervals"][i]))
		var new_pc = wrap12(tonic_pc + int(mode["intervals"][i]))
		# Пониженные ступени показываем с бемолем, повышенные — с диезом:
		# так подсказка остаётся музыкально привычной при любом переключателе.
		var new_flat = diff < 0
		details.append("%s%d: %s вместо %s" % [prefix, i + 1, short_name(new_pc, new_flat), short_name(old_pc, flat)])
	if details.is_empty():
		return "базовая формула (совпадает с ионийским)"
	return "; ".join(details)

static func pcs_to_intervals(root_pc: int, pcs: Array) -> Array:
	var result = []
	for pc in pcs:
		var iv = wrap12(int(pc) - root_pc)
		if not (iv in result):
			result.append(iv)
	result.sort()
	return result

static func chord_type_by_intervals(root_pc: int, pcs: Array) -> Dictionary:
	var intervals = pcs_to_intervals(root_pc, pcs)
	for chord in MusicData.CHORD_TYPES:
		if chord["intervals"] == intervals:
			return chord
	return {
		"id": "",
		"name": "Нет в справочнике",
		"symbol": "?",
		"intervals": intervals,
		"desc": "Такой набор нот пока не описан в справочнике аккордов."
	}

static func _degree_chord(tonic_pc: int, mode_id: String, degree: int, with_seventh: bool) -> Dictionary:
	var scale = scale_pcs(tonic_pc, mode_id)
	var deg = posmod(degree, 7)
	var root_pc = int(scale[deg])
	var indices = [deg, (deg + 2) % 7, (deg + 4) % 7]
	if with_seventh:
		indices.append((deg + 6) % 7)
	var pcs = []
	for index in indices:
		pcs.append(int(scale[index]))
	var type = chord_type_by_intervals(root_pc, pcs)
	return {
		"degree": deg,
		"root_pc": root_pc,
		"pcs": pcs,
		"type": type,
		"known": str(type["id"]) != ""
	}

static func degree_triad(tonic_pc: int, mode_id: String, degree: int) -> Dictionary:
	return _degree_chord(tonic_pc, mode_id, degree, false)

static func degree_seventh(tonic_pc: int, mode_id: String, degree: int) -> Dictionary:
	return _degree_chord(tonic_pc, mode_id, degree, true)

static func chord_pcs_equal(a: Array, b: Array) -> bool:
	if a.size() != b.size():
		return false
	var sa = []
	var sb = []
	for x in a:
		sa.append(wrap12(int(x)))
	for x in b:
		sb.append(wrap12(int(x)))
	sa.sort()
	sb.sort()
	return str(sa) == str(sb)
