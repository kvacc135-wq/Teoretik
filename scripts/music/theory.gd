extends RefCounted

const MusicData = preload("res://scripts/music/music_data.gd")
const Loc = preload("res://scripts/i18n/loc.gd")
const ROMANS = ["I", "II", "III", "IV", "V", "VI", "VII"]
const INVERSION_NAMES = ["Основной вид", "1-е обращение", "2-е обращение", "3-е обращение"]
const MIN_OCTAVE := 3
const MAX_OCTAVE := 5
const INTERVAL_INFO = {
	"большая секунда": {"short": "б.2", "family": "second"},
	"малая терция": {"short": "м.3", "family": "third"},
	"большая терция": {"short": "б.3", "family": "third"},
	"чистая кварта": {"short": "ч.4", "family": "fourth"},
	"увеличенная кварта": {"short": "ув.4", "family": "fourth"},
	"уменьшённая квинта": {"short": "ум.5", "family": "fifth"},
	"чистая квинта": {"short": "ч.5", "family": "fifth"},
	"увеличенная квинта": {"short": "ув.5", "family": "fifth"},
	"уменьшённая септима": {"short": "ум.7", "family": "seventh"},
	"малая септима": {"short": "м.7", "family": "seventh"},
	"большая септима": {"short": "б.7", "family": "seventh"}
}
const INTERVAL_FAMILY_INFO = [
	{"key": "second", "title": "Секунда", "steps": 2, "steps_text": "2 ступени", "semitones": "1–2 полутона"},
	{"key": "third", "title": "Терция", "steps": 3, "steps_text": "3 ступени", "semitones": "3–4 полутона"},
	{"key": "fourth", "title": "Кварта", "steps": 4, "steps_text": "4 ступени", "semitones": "5–6 полутонов"},
	{"key": "fifth", "title": "Квинта", "steps": 5, "steps_text": "5 ступеней", "semitones": "6–8 полутонов"},
	{"key": "seventh", "title": "Септима", "steps": 7, "steps_text": "7 ступеней", "semitones": "9–11 полутонов"}
]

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
	if Loc.language == "en":
		return short_name(pc, flat)
	return "%s (%s)" % [ru_name(pc, flat), short_name(pc, flat)]

static func note_midi(pc: int, octave: int) -> int:
	# Научная нотация: C4 = 60, C3 = 48, C5 = 72.
	return 12 * (octave + 1) + wrap12(pc)

static func midi_note_label(midi: int, flat: bool = false) -> String:
	var octave = floori(float(midi) / 12.0) - 1
	return "%s%d" % [short_name(wrap12(midi), flat), octave]

static func chord_tone_count(chord_id: String) -> int:
	var chord = MusicData.chord_by_id(chord_id)
	return int(chord["intervals"].size())

static func inversion_name(inversion: int) -> String:
	var index = clampi(inversion, 0, INVERSION_NAMES.size() - 1)
	if Loc.language == "en":
		return ["Root position", "1st inversion", "2nd inversion", "3rd inversion"][index]
	return INVERSION_NAMES[index]

static func inversion_midis(root_pc: int, chord_id: String, inversion: int, octave: int) -> Array:
	var chord = MusicData.chord_by_id(chord_id)
	var intervals = chord["intervals"]
	var count = intervals.size()
	if count <= 0:
		return []
	var inv = clampi(inversion, 0, count - 1)
	var base_midi = note_midi(root_pc, octave)
	var result = []
	for j in range(count):
		var tone_index = inv + j
		var value = int(intervals[tone_index % count])
		if tone_index >= count:
			value += 12
		result.append(base_midi + value)
	return result

static func chord_tone_role(chord_id: String, tone_index: int) -> String:
	var chord = MusicData.chord_by_id(chord_id)
	var intervals = chord["intervals"]
	var count = intervals.size()
	if count <= 0:
		return Loc.t("нота аккорда", "chord tone")
	var index = clampi(tone_index, 0, count - 1)
	if index == 0:
		return Loc.t("основной тон", "root")
	if count >= 4 and index == 3:
		return Loc.t("септима", "seventh")
	if index == 2:
		return Loc.t("квинта", "fifth")
	if index == 1:
		var iv = int(intervals[1])
		if iv == 2:
			return Loc.t("секунда", "second")
		if iv == 3 or iv == 4:
			return Loc.t("терция", "third")
		if iv == 5:
			return Loc.t("кварта", "fourth")
	return Loc.t("нота аккорда", "chord tone")

static func window_chord_midis(pcs: Array, octave: int) -> Array:
	var window_start = note_midi(0, octave)
	var result = []
	for pc in pcs:
		result.append(window_start + wrap12(int(pc)))
	result.sort()
	return result

static func voicing_inversion(pcs_in_root_order: Array, midis: Array) -> int:
	if midis.is_empty():
		return 0
	var bass_pc = wrap12(int(midis[0]))
	for i in range(pcs_in_root_order.size()):
		if wrap12(int(pcs_in_root_order[i])) == bass_pc:
			return i
	return 0

static func interval_display(interval_name: String) -> String:
	return Loc.interval_name(interval_name)

static func interval_short(interval_name: String) -> String:
	if Loc.language == "en":
		var en_map = {
			"большая секунда": "M2", "малая терция": "m3", "большая терция": "M3",
			"чистая кварта": "P4", "увеличенная кварта": "A4", "уменьшённая квинта": "d5",
			"чистая квинта": "P5", "увеличенная квинта": "A5", "уменьшённая септима": "d7",
			"малая септима": "m7", "большая септима": "M7"
		}
		return str(en_map.get(interval_name, ""))
	var info = INTERVAL_INFO.get(interval_name, {})
	if info.is_empty():
		return ""
	return str(info.get("short", ""))

static func interval_family(interval_name: String) -> String:
	if interval_name == "основной тон":
		return "root"
	var info = INTERVAL_INFO.get(interval_name, {})
	if info.is_empty():
		return ""
	return str(info.get("family", ""))

static func semitones_text(count: int) -> String:
	if Loc.language == "en":
		if absi(count) == 1:
			return "%d semitone" % count
		return "%d semitones" % count
	var n = absi(count)
	if n % 100 >= 11 and n % 100 <= 14:
		return "%d полутонов" % count
	var last = n % 10
	if last == 1:
		return "%d полутон" % count
	if last >= 2 and last <= 4:
		return "%d полутона" % count
	return "%d полутонов" % count

static func chord_root_intervals(chord_id: String) -> Array:
	var chord = MusicData.chord_by_id(chord_id)
	if chord.has("root_intervals"):
		return chord["root_intervals"]
	return []

static func chord_step_intervals(chord_id: String) -> Array:
	var chord = MusicData.chord_by_id(chord_id)
	if chord.has("step_intervals"):
		return chord["step_intervals"]
	return []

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
	var title = Loc.field(mode, "name")
	var alias = Loc.field(mode, "alias")
	if alias != "":
		title += " (%s)" % alias
	return title

static func mode_label(tonic_pc: int, mode_id: String, flat: bool = false) -> String:
	var mode = MusicData.mode_by_id(mode_id)
	if Loc.language == "en":
		return "%s %s" % [note_label(tonic_pc, flat), Loc.field(mode, "short")]
	return "%s, %s" % [note_label(tonic_pc, flat), Loc.field(mode, "short")]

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
		return Loc.t("базовая формула, совпадает с ионийским", "basic formula, same as Ionian")
	return Loc.t("отличия от ионийского: ", "differences from Ionian: ") + ", ".join(diffs)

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
		if Loc.language == "en":
			details.append("%s%d: %s instead of %s" % [prefix, i + 1, short_name(new_pc, new_flat), short_name(old_pc, flat)])
		else:
			details.append("%s%d: %s вместо %s" % [prefix, i + 1, short_name(new_pc, new_flat), short_name(old_pc, flat)])
	if details.is_empty():
		return Loc.t("базовая формула (совпадает с ионийским)", "basic formula (same as Ionian)")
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
		"name": Loc.t("Нет в справочнике", "Not in the reference"),
		"symbol": "?",
		"intervals": intervals,
		"desc": Loc.t("Такой набор нот пока не описан в справочнике аккордов.", "This set of notes is not described in the chord reference yet.")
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
