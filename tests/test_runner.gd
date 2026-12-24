extends SceneTree

const MusicData = preload("res://scripts/music/music_data.gd")
const Theory = preload("res://scripts/music/theory.gd")
const Recommendations = preload("res://scripts/music/recommendations.gd")
const PhraseModel = preload("res://scripts/music/phrase_model.gd")
const SampleBank = preload("res://scripts/audio/sample_bank.gd")
const GuitarSampleBank = preload("res://scripts/audio/guitar_sample_bank.gd")
const AppState = preload("res://scripts/app_state.gd")
const Guitar = preload("res://scripts/music/guitar.gd")
const HelpContent = preload("res://scripts/help/help_content.gd")
const HelpReference = preload("res://scripts/help/help_reference.gd")
const HelpLink = preload("res://scripts/ui/help_link.gd")
const Loc = preload("res://scripts/i18n/loc.gd")

var _passed := 0
var _failed := 0

func _initialize() -> void:
	Loc.set_language("ru")
	_test_theory()
	_test_intervals()
	_test_compatibility()
	_test_degrees()
	_test_app_state()
	_test_phrase()
	_test_samples()
	_test_guitar()
	_test_guitar_shapes()
	_test_guitar_samples()
	_test_help()
	_test_localization()
	print("")
	if _failed == 0:
		print("ВСЕ ТЕСТЫ ПРОЙДЕНЫ: %d" % _passed)
		quit(0)
	else:
		print("ПРОВАЛЕНО: %d, пройдено: %d" % [_failed, _passed])
		quit(1)

func _ok(condition: bool, label: String) -> void:
	if condition:
		_passed += 1
	else:
		_failed += 1
		print("FAIL: " + label)

func _eq(actual, expected, label: String) -> void:
	if actual == expected:
		_passed += 1
	else:
		_failed += 1
		print("FAIL: %s | получено: %s | ожидалось: %s" % [label, str(actual), str(expected)])

func _eq_arr(actual: Array, expected: Array, label: String) -> void:
	if str(actual) == str(expected):
		_passed += 1
	else:
		_failed += 1
		print("FAIL: %s | получено: %s | ожидалось: %s" % [label, str(actual), str(expected)])

func _approx(actual: float, expected: float, label: String) -> void:
	if absf(actual - expected) <= 0.0001:
		_passed += 1
	else:
		_failed += 1
		print("FAIL: %s | получено: %s | ожидалось: %s" % [label, str(actual), str(expected)])

func _sorted(arr: Array) -> Array:
	var result = arr.duplicate()
	result.sort()
	return result

func _ids(fits: Array) -> Array:
	var result = []
	for fit in fits:
		result.append(str(fit["mode_id"]))
	return result

func _modes_of(arr: Array, key: String) -> Array:
	var result = []
	for item in arr:
		result.append(str(item[key]))
	return result

func _has_cyrillic(text: String) -> bool:
	var regex = RegEx.new()
	regex.compile("[А-Яа-яЁё]")
	return regex.search(text) != null

func _find_fit(arr: Array, tonic: int, mode_id: String) -> Dictionary:
	for fit in arr:
		if int(fit["tonic_pc"]) == tonic and str(fit["mode_id"]) == mode_id:
			return fit
	return {}

func _triad_symbols(tonic: int, mode_id: String, flat: bool) -> Array:
	var result = []
	for deg in range(7):
		var triad = Theory.degree_triad(tonic, mode_id, deg)
		result.append(Theory.chord_symbol_from_type(int(triad["root_pc"]), triad["type"], flat))
	return result

func _seventh_symbols(tonic: int, mode_id: String, flat: bool) -> Array:
	var result = []
	for deg in range(7):
		var seventh = Theory.degree_seventh(tonic, mode_id, deg)
		result.append(Theory.chord_symbol_from_type(int(seventh["root_pc"]), seventh["type"], flat))
	return result

func _test_theory() -> void:
	print("--- Теория ---")
	_eq(Theory.note_label(1, false), "До-диез (C#)", "диезная подпись")
	_eq(Theory.note_label(1, true), "Ре-бемоль (Db)", "бемольная подпись")
	_eq(Theory.note_midi(0, 3), 48, "note_midi C3")
	_eq(Theory.note_midi(0, 4), 60, "note_midi C4")
	_eq(Theory.note_midi(11, 4), 71, "note_midi B4")
	_eq(Theory.note_midi(0, 5), 72, "note_midi C5")
	_eq(Theory.note_midi(1, 5), 73, "note_midi C#5")
	_eq(Theory.midi_note_label(60, false), "C4", "midi_note_label 60")
	_eq(Theory.midi_note_label(70, false), "A#4", "midi_note_label 70 sharp")
	_eq(Theory.midi_note_label(70, true), "Bb4", "midi_note_label 70 flat")
	_eq(Theory.midi_note_label(73, true), "Db5", "midi_note_label 73 flat")
	_eq(Theory.midi_note_label(84, false), "C6", "midi_note_label 84")

	var expected_chords = {
		"major": [0, 4, 7], "minor": [0, 3, 7], "dim": [0, 3, 6], "aug": [0, 4, 8],
		"sus2": [0, 2, 7], "sus4": [0, 5, 7], "7": [0, 4, 7, 10], "maj7": [0, 4, 7, 11],
		"m7": [0, 3, 7, 10], "m7b5": [0, 3, 6, 10], "dim7": [0, 3, 6, 9]
	}
	for id in expected_chords.keys():
		_eq_arr(Theory.chord_pcs(0, id), expected_chords[id], "интервалы аккорда " + id)
	_eq_arr(Theory.chord_pcs(1, "minor"), [1, 4, 8], "C#m")
	_eq_arr(Theory.chord_pcs(11, "7"), [11, 3, 6, 9], "B7")

	var expected_scales = {
		"ionian": [0, 2, 4, 5, 7, 9, 11],
		"dorian": [0, 2, 3, 5, 7, 9, 10],
		"phrygian": [0, 1, 3, 5, 7, 8, 10],
		"lydian": [0, 2, 4, 6, 7, 9, 11],
		"mixolydian": [0, 2, 4, 5, 7, 9, 10],
		"aeolian": [0, 2, 3, 5, 7, 8, 10],
		"locrian": [0, 1, 3, 5, 6, 8, 10]
	}
	for id in expected_scales.keys():
		_eq_arr(Theory.scale_pcs(0, id), expected_scales[id], "ноты лада C " + id)
		_eq(Theory.scale_pcs(0, id).size(), 7, "семь нот в ладу " + id)
	_eq_arr(_sorted(Theory.scale_pcs(0, "ionian")), _sorted(Theory.scale_pcs(2, "dorian")), "C Ionian = D Dorian по нотам")

	_eq_arr(_triad_symbols(0, "ionian", false), ["C", "Dm", "Em", "F", "G", "Am", "Bdim"], "C Ionian трезвучия")
	_eq_arr(_seventh_symbols(0, "ionian", false), ["Cmaj7", "Dm7", "Em7", "Fmaj7", "G7", "Am7", "Bm7b5"], "C Ionian септаккорды")
	_eq_arr(_triad_symbols(0, "aeolian", true), ["Cm", "Ddim", "Eb", "Fm", "Gm", "Ab", "Bb"], "C Aeolian трезвучия (бемоли)")
	_eq_arr(_triad_symbols(0, "aeolian", false), ["Cm", "Ddim", "D#", "Fm", "Gm", "G#", "A#"], "C Aeolian трезвучия (диезы)")
	_eq_arr(_seventh_symbols(0, "aeolian", true), ["Cm7", "Dm7b5", "Ebmaj7", "Fm7", "Gm7", "Abmaj7", "Bb7"], "C Aeolian септаккорды (бемоли)")
	_eq_arr(_triad_symbols(0, "lydian", false), ["C", "D", "Em", "F#dim", "G", "Am", "Bm"], "C Lydian трезвучия")
	_eq_arr(_triad_symbols(0, "locrian", true), ["Cdim", "Db", "Ebm", "Fm", "Gb", "Ab", "Bbm"], "C Locrian трезвучия (бемоли)")
	_eq_arr(_triad_symbols(0, "locrian", false), ["Cdim", "C#", "D#m", "Fm", "F#", "G#", "A#m"], "C Locrian трезвучия (диезы)")
	_eq_arr(_seventh_symbols(0, "locrian", true), ["Cm7b5", "Dbmaj7", "Ebm7", "Fm7", "Gbmaj7", "Ab7", "Bbm7"], "C Locrian септаккорды (бемоли)")

	_eq_arr(Theory.mode_diff_from_ionian("ionian"), [], "отличия ionian")
	_eq_arr(Theory.mode_diff_from_ionian("dorian"), ["b3", "b7"], "отличия dorian")
	_eq_arr(Theory.mode_diff_from_ionian("phrygian"), ["b2", "b3", "b6", "b7"], "отличия phrygian")
	_eq_arr(Theory.mode_diff_from_ionian("lydian"), ["#4"], "отличия lydian")
	_eq_arr(Theory.mode_diff_from_ionian("mixolydian"), ["b7"], "отличия mixolydian")
	_eq_arr(Theory.mode_diff_from_ionian("aeolian"), ["b3", "b6", "b7"], "отличия aeolian")
	_eq_arr(Theory.mode_diff_from_ionian("locrian"), ["b2", "b3", "b5", "b6", "b7"], "отличия locrian")

	_eq(Theory.chord_tone_count("major"), 3, "тонов в трезвучии: 3")
	_eq(Theory.chord_tone_count("sus4"), 3, "тонов в sus4: 3")
	_eq(Theory.chord_tone_count("maj7"), 4, "тонов в maj7: 4")
	_eq(Theory.chord_tone_count("dim7"), 4, "тонов в dim7: 4")
	_eq(Theory.inversion_name(0), "Основной вид", "название формы 0")
	_eq(Theory.inversion_name(1), "1-е обращение", "название формы 1")
	_eq(Theory.inversion_name(2), "2-е обращение", "название формы 2")
	_eq(Theory.inversion_name(3), "3-е обращение", "название формы 3")

	_eq_arr(Theory.inversion_midis(0, "major", 0, 4), [60, 64, 67], "C major основной вид, окт. 4")
	_eq_arr(Theory.inversion_midis(0, "major", 1, 4), [64, 67, 72], "C major 1-е обращение, окт. 4")
	_eq_arr(Theory.inversion_midis(0, "major", 2, 4), [67, 72, 76], "C major 2-е обращение, окт. 4")
	_eq_arr(Theory.inversion_midis(0, "maj7", 0, 4), [60, 64, 67, 71], "Cmaj7 основной вид, окт. 4")
	_eq_arr(Theory.inversion_midis(0, "maj7", 1, 4), [64, 67, 71, 72], "Cmaj7 1-е обращение, окт. 4")
	_eq_arr(Theory.inversion_midis(0, "maj7", 2, 4), [67, 71, 72, 76], "Cmaj7 2-е обращение, окт. 4")
	_eq_arr(Theory.inversion_midis(0, "maj7", 3, 4), [71, 72, 76, 79], "Cmaj7 3-е обращение, окт. 4")
	_eq_arr(Theory.inversion_midis(0, "sus4", 2, 4), [67, 72, 77], "Csus4 2-е обращение, окт. 4")
	_eq_arr(Theory.inversion_midis(11, "major", 0, 4), [71, 75, 78], "B major основной вид, окт. 4")
	_eq_arr(Theory.inversion_midis(11, "major", 1, 4), [75, 78, 83], "B major 1-е обращение, окт. 4")
	_eq_arr(Theory.inversion_midis(11, "major", 2, 4), [78, 83, 87], "B major 2-е обращение, окт. 4")

	_eq(Theory.chord_tone_role("major", 0), "основной тон", "роль тона 0 трезвучия")
	_eq(Theory.chord_tone_role("major", 1), "терция", "роль тона 1 трезвучия")
	_eq(Theory.chord_tone_role("major", 2), "квинта", "роль тона 2 трезвучия")
	_eq(Theory.chord_tone_role("maj7", 3), "септима", "роль тона 3 септаккорда")
	_eq(Theory.chord_tone_role("sus2", 1), "секунда", "роль тона 1 sus2")
	_eq(Theory.chord_tone_role("sus4", 1), "кварта", "роль тона 1 sus4")

	_eq_arr(Theory.window_chord_midis([0, 4, 7], 4), [60, 64, 67], "окно C4–B4: C major")
	_eq_arr(Theory.window_chord_midis([5, 9, 0], 4), [60, 65, 69], "окно C4–B4: F major (2-е обращение)")
	_eq_arr(Theory.window_chord_midis([11, 3, 6], 4), [63, 66, 71], "окно C4–B4: B major (1-е обращение)")
	_eq_arr(Theory.window_chord_midis([11, 3, 6], 5), [75, 78, 83], "окно C5–B5: B major")
	_eq(Theory.voicing_inversion([0, 4, 7], [60, 64, 67]), 0, "инверсия C major в окне")
	_eq(Theory.voicing_inversion([11, 3, 6], [63, 66, 71]), 1, "инверсия B major в окне")
	_eq(Theory.voicing_inversion([5, 9, 0], [60, 65, 69]), 2, "инверсия F major в окне")

func _test_intervals() -> void:
	print("--- Интервалы ---")
	_eq_arr(Theory.chord_root_intervals("dim7"), ["основной тон", "малая терция", "уменьшённая квинта", "уменьшённая септима"], "Cdim7: интервалы от корня")
	_eq_arr(Theory.chord_step_intervals("dim7"), ["малая терция", "малая терция", "малая терция"], "Cdim7: шаги между нотами")
	_eq(Theory.interval_short("уменьшённая септима"), "ум.7", "короткое имя ум.7")
	_eq(Theory.interval_short("большая терция"), "б.3", "короткое имя б.3")
	_eq(Theory.interval_family("чистая кварта"), "fourth", "семейство кварты")
	_eq(Theory.interval_family("основной тон"), "root", "семейство корня")
	_eq(Theory.semitones_text(1), "1 полутон", "1 полутон")
	_eq(Theory.semitones_text(3), "3 полутона", "3 полутона")
	_eq(Theory.semitones_text(5), "5 полутонов", "5 полутонов")
	_eq(Theory.semitones_text(11), "11 полутонов", "11 полутонов")
	var all_known = true
	var sizes_ok = true
	for chord in MusicData.CHORD_TYPES:
		var root_names = Theory.chord_root_intervals(str(chord["id"]))
		var step_names = Theory.chord_step_intervals(str(chord["id"]))
		if root_names.size() != chord["intervals"].size() or step_names.size() != chord["intervals"].size() - 1:
			sizes_ok = false
		for i in range(root_names.size()):
			if i > 0 and Theory.interval_short(str(root_names[i])) == "":
				all_known = false
		for i in range(step_names.size()):
			if Theory.interval_short(str(step_names[i])) == "":
				all_known = false
	_ok(sizes_ok, "размеры root_intervals/step_intervals совпадают с числом тонов")
	_ok(all_known, "все интервалы аккордов есть в INTERVAL_INFO")

func _test_compatibility() -> void:
	print("--- Совместимость ---")
	var major_c = Recommendations.evaluate_modes(0, "major")
	_eq_arr(_ids(major_c["fits"]), ["ionian", "lydian", "mixolydian"], "C major: подходящие лады")
	_eq_arr(_ids(major_c["partials"]), ["dorian", "phrygian", "aeolian", "locrian"], "C major: неполные лады")
	var locrian_fit = _find_fit(major_c["partials"], 0, "locrian")
	_eq_arr(locrian_fit["missing"], [4, 7], "C major в C Locrian: не хватает E и G")
	_approx(float(locrian_fit["coverage"]), 1.0 / 3.0, "C major в C Locrian: покрытие 1/3")
	_ok(Recommendations.fit_reason(major_c["fits"][0], false).contains("C, E, G"), "причина для C Ionian содержит ноты аккорда")
	_ok(Recommendations.fit_reason(locrian_fit, false).contains("E, G"), "причина для Locrian содержит недостающие ноты")

	# Csus4 = C, F, G. C Lydian содержит F# вместо F, поэтому не подходит; C Locrian содержит F, но не G.
	var sus4_c = Recommendations.evaluate_modes(0, "sus4")
	_eq(sus4_c["fits"].size(), 5, "Csus4: пять полных совпадений")
	_eq_arr(_ids(sus4_c["fits"]), ["ionian", "dorian", "phrygian", "mixolydian", "aeolian"], "Csus4: список подходящих")
	_eq_arr(_ids(sus4_c["partials"]), ["lydian", "locrian"], "Csus4: неполные лады")
	_eq_arr(_find_fit(sus4_c["partials"], 0, "lydian")["missing"], [5], "Csus4 в Lydian: не хватает F")
	_eq_arr(_find_fit(sus4_c["partials"], 0, "locrian")["missing"], [7], "Csus4 в Locrian: не хватает G")

	var aug_c = Recommendations.evaluate_modes(0, "aug")
	_eq(aug_c["fits"].size(), 0, "Caug: полных совпадений от C нет")
	_eq(aug_c["partials"].size(), 7, "Caug: все 7 ладов неполные")
	_approx(float(aug_c["partials"][0]["coverage"]), 2.0 / 3.0, "Caug: лучшее покрытие 2/3")
	_eq(aug_c["shifted"].size(), 0, "Caug: полных совпадений среди всех тоник нет")

	var dim7_c = Recommendations.evaluate_modes(0, "dim7")
	_eq(dim7_c["fits"].size(), 0, "Cdim7: полных совпадений от C нет")
	_eq(dim7_c["shifted"].size(), 0, "Cdim7: полных совпадений среди всех тоник нет")

	var shifted = major_c["shifted"]
	_ok(shifted.size() > 6, "C major: примеров с другими тониками больше шести")
	var f_ionian = _find_fit(shifted, 5, "ionian")
	_ok(not f_ionian.is_empty(), "C major в F Ionian найден")
	if not f_ionian.is_empty():
		_eq(int(f_ionian["degree"]), 4, "C major в F Ionian — V ступень")
		_eq(str(f_ionian["tier"]), "shifted", "C major в F Ionian — shifted")
		_eq(int(f_ionian["fifth_distance"]), 1, "F от C — один шаг по квинтовому кругу")
		var reason = Recommendations.fit_reason(f_ionian, false)
		_ok(reason.contains("V ступень") and reason.contains("F") and reason.contains("а не C"), "причина для F Ionian: V ступень и центр F, а не C")
	var g_ionian = _find_fit(shifted, 7, "ionian")
	_ok(not g_ionian.is_empty(), "C major в G Ionian найден")
	if not g_ionian.is_empty():
		_eq(int(g_ionian["degree"]), 3, "C major в G Ionian — IV ступень")
	var sorted_ok = true
	for i in range(1, shifted.size()):
		if int(shifted[i - 1]["fifth_distance"]) > int(shifted[i]["fifth_distance"]):
			sorted_ok = false
	_ok(sorted_ok, "shifted отсортированы по расстоянию на квинтовом круге")

	# G major: подходящие лады от G.
	var major_g = Recommendations.evaluate_modes(7, "major")
	_eq_arr(_ids(major_g["fits"]), ["ionian", "lydian", "mixolydian"], "G major: подходящие лады")

func _test_degrees() -> void:
	print("--- Ступени и каденции ---")
	var ionian_rows = Recommendations.degree_rows(0, "ionian")
	_eq(ionian_rows.size(), 7, "7 ступеней")
	_eq(str(ionian_rows[0]["role_key"]), "stable", "I Ionian — устойчивость")
	_eq(str(ionian_rows[4]["role_key"]), "tension", "V Ionian — напряжение")
	_ok(str(ionian_rows[3]["role_key"]) == "movement", "IV Ionian — движение")
	_ok(str(ionian_rows[4]["reason"]) != "", "у роли есть причина")

	_eq(str(Recommendations.degree_rows(0, "phrygian")[1]["role_key"]), "tension", "bII Phrygian — напряжение")
	_eq(str(Recommendations.degree_rows(0, "mixolydian")[6]["role_key"]), "color", "bVII Mixolydian — краска")
	_eq(str(Recommendations.degree_rows(0, "lydian")[6]["role_key"]), "color", "vii Lydian — краска, не напряжение")
	_eq(str(Recommendations.degree_rows(0, "lydian")[3]["role_key"]), "tension", "#IV Lydian — напряжение")
	_eq(str(Recommendations.degree_rows(0, "locrian")[0]["role_key"]), "unstable", "I Locrian — условная опора")
	_eq(str(Recommendations.degree_rows(0, "locrian")[4]["role_key"]), "color", "V Locrian — краска")
	_eq(str(Recommendations.degree_rows(0, "aeolian")[1]["role_key"]), "tension", "ii° Aeolian — напряжение")
	_eq(str(Recommendations.degree_rows(0, "dorian")[4]["role_key"]), "movement", "v Dorian — мягкое движение")

	_eq_arr(Recommendations.selected_chord_matches(0, "ionian", 0, "major"), [0], "C major — I ступень C Ionian")
	_eq_arr(Recommendations.selected_chord_matches(0, "ionian", 0, "maj7"), [0], "Cmaj7 — I ступень C Ionian")
	_eq_arr(Recommendations.selected_chord_matches(0, "ionian", 0, "7"), [], "C7 не является ступенью C Ionian")
	_eq_arr(Recommendations.selected_chord_matches(0, "mixolydian", 0, "7"), [0], "C7 — I ступень C Mixolydian")

	var all_have_three = true
	for mode in MusicData.MODES:
		var mode_id = str(mode["id"])
		var cands = Recommendations.cadence_suggestions(0, mode_id, false)
		if cands.size() < 3:
			all_have_three = false
			_eq(cands.size(), 3, "каденций не меньше 3 для " + mode_id)
			continue
		for cand in cands:
			var degrees = cand["degrees"]
			if int(degrees[degrees.size() - 1]) != 0:
				_eq(int(degrees[degrees.size() - 1]), 0, "каденция заканчивается на I для " + mode_id)
			if str(cand["reason"]) == "":
				_ok(false, "пустая причина каденции для " + mode_id)
			if cand["numerals"].size() != degrees.size() or cand["chord_labels"].size() != degrees.size():
				_ok(false, "подписи каденции не совпадают с числом ступеней для " + mode_id)
	_ok(all_have_three, "для каждого лада есть минимум 3 каденции")

	_ok(_has_degrees(Recommendations.cadence_suggestions(0, "ionian"), [4, 0]), "C Ionian содержит V→I")
	_ok(_has_degrees(Recommendations.cadence_suggestions(0, "mixolydian"), [6, 0]), "C Mixolydian содержит bVII→I")
	_ok(_has_degrees(Recommendations.cadence_suggestions(0, "aeolian"), [5, 6, 0]), "C Aeolian содержит bVI→bVII→I")
	_ok(_has_degrees(Recommendations.cadence_suggestions(0, "lydian"), [4, 0]), "C Lydian содержит V→I")
	_ok(_has_degrees(Recommendations.cadence_suggestions(0, "lydian"), [1, 4, 0]), "C Lydian содержит II→V→I")
	_ok(_has_degrees(Recommendations.cadence_suggestions(0, "phrygian"), [1, 0]), "C Phrygian содержит bII→I")
	_ok(not _has_degrees(Recommendations.cadence_suggestions(0, "locrian"), [4, 0]), "у Locrian нет сильного V→I")
	_eq(str(Recommendations.cadence_suggestions(0, "locrian")[0]["strength"]), "Условное тяготение", "Locrian: каденции условные")

	# Пример подписи аккорда с бемолями.
	var rows_c = Recommendations.degree_rows(0, "aeolian")
	_eq(Theory.chord_symbol_from_type(int(rows_c[2]["triad"]["root_pc"]), rows_c[2]["triad"]["type"], true), "Eb", "Eb в C Aeolian (бемольная подпись)")
	_eq(Theory.chord_symbol_from_type(int(rows_c[2]["triad"]["root_pc"]), rows_c[2]["triad"]["type"], false), "D#", "D# в C Aeolian (диезная подпись)")

func _has_degrees(cands: Array, degrees: Array) -> bool:
	for cand in cands:
		if str(cand["degrees"]) == str(degrees):
			return true
	return false

func _test_app_state() -> void:
	print("--- Состояние аккорда ---")
	var app = AppState.new()
	_eq(app.chord_inversion, 0, "старт: основной вид")
	app.set_chord("maj7")
	app.set_chord_inversion(3)
	_eq(app.chord_inversion, 3, "3-е обращение септаккорда")
	app.set_chord_inversion(9)
	_eq(app.chord_inversion, 3, "обращение клампится по числу тонов")
	app.set_chord("major")
	_eq(app.chord_inversion, 0, "при смене на трезвучие недопустимое обращение сбрасывается")
	app.set_chord_inversion(2)
	_eq(app.chord_inversion, 2, "2-е обращение трезвучия")
	app.set_chord("maj7")
	_eq(app.chord_inversion, 2, "допустимое обращение сохраняется при смене типа")
	app.set_chord_inversion(-1)
	_eq(app.chord_inversion, 0, "отрицательное обращение становится основным видом")
	_eq(app.sound_source, "bass", "старт: басс-секвенсор")
	app.set_sound_source("guitar")
	_eq(app.sound_source, "guitar", "переключение на гитару")
	_eq(app.chord_octave, 3, "гитара: октава аккордов по умолчанию 3")
	_eq(app.melody_octave, 3, "гитара: октава мелодии по умолчанию 3")
	app.set_sound_source("bass")
	_eq(app.sound_source, "bass", "переключение на басс-секвенсор")
	_eq(app.chord_octave, 4, "бас: октава аккордов по умолчанию 4")
	_eq(app.melody_octave, 4, "бас: октава мелодии по умолчанию 4")
	app.set_sound_source("unknown")
	_eq(app.sound_source, "bass", "неизвестный источник игнорируется")
	_eq(app.language, "en", "старт: английский язык")
	app.set_language("ru")
	_eq(app.language, "ru", "переключение языка на русский")
	app.set_language("de")
	_eq(app.language, "ru", "неизвестный язык игнорируется")
	app.set_language("en")
	_eq(app.language, "en", "переключение языка обратно на английский")
	_eq(AppState.default_octave_for_source("bass"), 4, "басс-секвенсор: октава по умолчанию 4")
	_eq(AppState.default_octave_for_source("guitar"), 3, "гитара: октава по умолчанию 3")
	_eq(app.chord_octave, 4, "старт: октава аккордов 4")
	_eq(app.melody_octave, 4, "старт: октава мелодии 4")
	_eq(AppState.FONT_SCALE_DEFAULT, 100, "масштаб шрифта по умолчанию 100%")
	_eq(AppState.FONT_SCALE_MIN, 80, "минимальный масштаб 80%")
	_eq(AppState.FONT_SCALE_MAX, 160, "максимальный масштаб 160%")
	_eq(app.font_scale_percent, 100, "старт: масштаб шрифта 100%")
	app.set_font_scale_percent(125)
	_eq(app.font_scale_percent, 125, "установка масштаба 125%")
	app.set_font_scale_percent(500)
	_eq(app.font_scale_percent, 160, "верхняя граница масштаба")
	app.set_font_scale_percent(10)
	_eq(app.font_scale_percent, 80, "нижняя граница масштаба")
	_eq(app.guitar_shape_mode, "auto", "старт: аппликатуры авто")
	app.set_guitar_shape_mode("low")
	_eq(app.guitar_shape_mode, "low", "режим низкой позиции")
	app.set_guitar_shape_mode("bad")
	_eq(app.guitar_shape_mode, "low", "неизвестный режим аппликатур игнорируется")
	app.set_guitar_shape_mode("high")
	_eq(app.guitar_shape_mode, "high", "режим высокой позиции")
	_eq(AppState.CHORD_DELAY_DEFAULT, 25, "задержка аккорда по умолчанию 25 мс")
	_eq(app.chord_delay_ms, 25, "старт: задержка аккорда 25 мс")
	app.set_chord_delay_ms(0)
	_eq(app.chord_delay_ms, 0, "задержку можно выключить")
	app.set_chord_delay_ms(-10)
	_eq(app.chord_delay_ms, 0, "нижняя граница задержки 0")
	app.set_chord_delay_ms(500)
	_eq(app.chord_delay_ms, 120, "верхняя граница задержки 120")
	app.set_chord_delay_ms(30)
	_eq(app.chord_delay_ms, 30, "установка задержки 30 мс")

func _test_phrase() -> void:
	print("--- Фраза (шаги) ---")
	var p = PhraseModel.new()
	_eq(p.step_count(), 4, "старт: 4 пустых шага")
	_eq(p.steps.size(), 4, "массив steps из 4 шагов")
	_eq(p.get_chord_degree(0), -1, "пустой аккорд шага")
	_eq(p.get_melody(0), -1, "пустая мелодия шага")
	_ok(not p.has_content(), "новая фраза пуста")

	_eq(p.add_step(), 4, "add_step возвращает индекс нового шага")
	_eq(p.step_count(), 5, "шагов стало 5")
	_eq_arr(p.get_chord_pcs(4, 0, "ionian"), [], "новый шаг пуст")
	p.remove_step(4)
	_eq(p.step_count(), 4, "удаление шага")

	p.set_chord(0, 0)
	p.set_melody(0, 4)
	p.set_chord(2, 4)
	p.set_melody(3, 1)
	_ok(p.has_content(), "фраза заполнена")
	_eq_arr(p.get_chord_pcs(0, 0, "ionian"), [0, 4, 7], "get_chord_pcs C major")
	_eq_arr(p.chord_midis(0, "ionian", 0, 3), [48, 52, 55], "MIDI C major, октава 3")
	_eq_arr(p.chord_midis(0, "ionian", 0), [60, 64, 67], "MIDI C major, октава 4 по умолчанию")
	_eq_arr(p.chord_midis(0, "ionian", 0, 5), [72, 76, 79], "MIDI C major, октава 5")
	_eq_arr(p.chord_midis(0, "lydian", 3, 3), [54, 57, 60], "F#dim в C Lydian, октава 3")
	_eq_arr(p.chord_midis(0, "lydian", 3), [66, 69, 72], "F#dim в C Lydian, октава 4")
	_eq_arr(p.chord_midis(0, "lydian", 3, 5), [78, 81, 84], "F#dim в C Lydian, октава 5")
	_eq_arr(p.chord_midis(0, "ionian", 3, 3), [53, 57, 60], "F major в C Ionian, октава 3")
	_eq_arr(p.chord_midis(0, "ionian", 3), [65, 69, 72], "F major в C Ionian, октава 4")

	var steps = p.to_steps(0, "ionian")
	_eq(steps.size(), 4, "to_steps: по элементу на шаг")
	_eq_arr(steps[0]["chord_midis"], [60, 64, 67], "шаг 1: C major, октава 4")
	_eq(int(steps[0]["melody_midi"]), 64, "шаг 1: E4")
	_eq_arr(steps[1]["chord_midis"], [], "шаг 2: нет аккорда")
	_eq(int(steps[1]["melody_midi"]), -1, "шаг 2: пауза")
	_eq_arr(steps[2]["chord_midis"], [67, 71, 74], "шаг 3: G major (V ступень C Ionian), октава 4")
	_eq(int(steps[2]["melody_midi"]), -1, "шаг 3: пауза")
	_eq_arr(steps[3]["chord_midis"], [], "шаг 4: нет аккорда")
	_eq(int(steps[3]["melody_midi"]), 61, "шаг 4: C#4")

	var steps_low = p.to_steps(0, "ionian", 3, 3)
	_eq_arr(steps_low[0]["chord_midis"], [48, 52, 55], "to_steps 3/3: шаг 1 C major, октава 3")
	_eq(int(steps_low[0]["melody_midi"]), 52, "to_steps 3/3: шаг 1 E3")
	var steps_high = p.to_steps(0, "ionian", 4, 5)
	_eq_arr(steps_high[0]["chord_midis"], [60, 64, 67], "to_steps 4/5: аккорд остаётся в октаве 4")
	_eq(int(steps_high[0]["melody_midi"]), 76, "to_steps 4/5: шаг 1 E5")
	_eq(int(steps_high[3]["melody_midi"]), 73, "to_steps 4/5: шаг 4 C#5")
	_eq(p.step_melody_midi(0, 0, 4), 64, "step_melody_midi 4: E4")
	_eq(p.step_melody_midi(0, 0, 5), 76, "step_melody_midi 5: E5")

	var high_b = PhraseModel.new()
	high_b.set_melody(0, 0)
	_eq(high_b.step_melody_midi(0, 11, 5), 84, "тоника B, до в октаве 5 -> MIDI 84 (выше B5)")

	# Однородный регистр: аккорды укладываются в окно C–B выбранной октавы.
	_eq_arr(p.chord_midis(11, "ionian", 0, 4, false), [71, 75, 78], "B major от корня вверх (окт. 4)")
	_eq_arr(p.chord_midis(11, "ionian", 0, 4, true), [63, 66, 71], "B major в окне C4–B4 (1-е обращение)")
	_eq_arr(p.chord_midis(0, "ionian", 3, 4, false), [65, 69, 72], "F major от корня вверх (окт. 4)")
	_eq_arr(p.chord_midis(0, "ionian", 3, 4, true), [60, 65, 69], "F major в окне C4–B4 (2-е обращение)")
	var uniform_ok = true
	for deg in range(7):
		var midis = p.chord_midis(11, "ionian", deg, 4, true)
		if midis.size() != 3:
			uniform_ok = false
			continue
		if int(midis[0]) >= int(midis[1]) or int(midis[1]) >= int(midis[2]):
			uniform_ok = false
		for midi in midis:
			if int(midi) < 60 or int(midi) > 71:
				uniform_ok = false
	_ok(uniform_ok, "B Ionian, uniform: все 7 трезвучий по возрастанию лежат в C4–B4")
	var b_phrase = PhraseModel.new()
	b_phrase.set_chord(0, 0)
	_eq_arr(b_phrase.to_steps(11, "ionian", 4, 4, false)[0]["chord_midis"], [71, 75, 78], "B Ionian to_steps без uniform")
	_eq_arr(b_phrase.to_steps(11, "ionian", 4, 4, true)[0]["chord_midis"], [63, 66, 71], "B Ionian to_steps с uniform")

	var scale_c = Theory.scale_pcs(0, "ionian")
	var chord_c = [0, 4, 7]
	_eq(str(Recommendations.step_status(4, chord_c, scale_c)["key"]), "stable", "E в C major — устойчиво")
	_eq(str(Recommendations.step_status(5, chord_c, scale_c)["key"]), "tension", "F в C major — напряжение")
	_eq(str(Recommendations.step_status(1, chord_c, scale_c)["key"]), "outside", "C# в C Ionian — вне лада")
	_eq(str(Recommendations.step_status(-1, chord_c, scale_c)["key"]), "rest", "пауза")
	_eq(str(Recommendations.step_status(5, [], scale_c)["key"]), "no_chord", "нота лада без аккорда — нет аккорда")
	_eq(str(Recommendations.step_status(1, [], scale_c)["key"]), "outside", "нота вне лада без аккорда — вне лада")

	var analysis = Recommendations.analyze_phrase(p, 0, "ionian")
	_eq(analysis["step_counts"].size(), 4, "analyze_phrase: по элементу на шаг")
	_eq(int(analysis["step_counts"][0]["stable"]), 1, "шаг 1: устойчиво")
	_eq(int(analysis["step_counts"][1]["rest"]), 1, "шаг 2: пауза")
	_eq(int(analysis["step_counts"][2]["rest"]), 1, "шаг 3: аккорд без мелодии — пауза")
	_eq(int(analysis["step_counts"][3]["outside"]), 1, "шаг 4: C# вне лада даже без аккорда")
	_eq(int(analysis["total"]["stable"]), 1, "итого устойчиво: 1")
	_eq(int(analysis["total"]["outside"]), 1, "итого вне лада: 1")
	_eq(int(analysis["total"]["rest"]), 2, "итого пауз: 2")

	# Мелодия F (5) поверх G major (V) в C Ionian даёт напряжение.
	p.set_melody(2, 5)
	_eq(int(Recommendations.analyze_phrase(p, 0, "ionian")["step_counts"][2]["tension"]), 1, "шаг 3: F поверх G major — напряжение")

	# Смена лада: аккорды пересчитываются по ступеням, мелодия сохраняется.
	var lydian_scale = Theory.scale_pcs(0, "lydian")
	_ok(not (5 in lydian_scale), "F не входит в C Lydian")
	_ok(6 in lydian_scale, "F# входит в C Lydian")
	_eq(p.get_melody(0), 4, "мелодия E сохранена после смены лада")
	_eq(p.get_melody(2), 5, "мелодия F сохранена после смены лада")
	_eq_arr(p.get_chord_pcs(0, 0, "lydian"), [0, 4, 7], "аккорд I ступени остался C major в Lydian")
	var lydian_analysis = Recommendations.analyze_phrase(p, 0, "lydian")
	_eq(int(lydian_analysis["step_counts"][0]["stable"]), 1, "C Lydian, шаг 1: E устойчиво")
	_eq(int(lydian_analysis["step_counts"][2]["outside"]), 1, "C Lydian, шаг 3: F вне лада")
	_eq(int(lydian_analysis["step_counts"][3]["outside"]), 1, "C Lydian, шаг 4: C# вне лада")
	_eq(int(lydian_analysis["total"]["outside"]), 2, "C Lydian: две ноты вне лада")

	# Минимум один шаг: удаление последнего шага очищает его, но не убирает.
	var q = PhraseModel.new()
	q.remove_step(0)
	q.remove_step(0)
	q.remove_step(0)
	_eq(q.step_count(), 1, "после удаления остался один шаг")
	q.set_chord(0, 0)
	q.remove_step(0)
	_eq(q.step_count(), 1, "единственный шаг не удаляется")
	_eq(q.get_chord_degree(0), -1, "единственный шаг очищен")
	_ok(not q.has_content(), "единственный шаг пуст")

	p.clear()
	_ok(not p.has_content(), "очистка фразы")
	_eq(p.step_count(), 4, "очистка возвращает 4 пустых шага")
	_eq_arr(p.to_steps(0, "ionian")[0]["chord_midis"], [], "после очистки шаг пуст")

func _test_help() -> void:
	print("--- Справка ---")
	var expected_ids = [
		"help_guide", "sound_pitch", "notes_octaves", "accidentals_enharmonic", "chromatic_diatonic",
		"interval_basics", "interval_table", "interval_second", "interval_third", "interval_fourth", "interval_fifth", "interval_seventh",
		"interval_quality", "interval_tritone", "interval_inversion", "interval_consonance", "interval_compound", "interval_ear",
		"chord_basics", "triads", "sus_chords", "sevenths", "inversions", "voicings_register", "nonchord_tones",
		"mode_scale_key", "scale_degrees", "major_minor", "harmonic_melodic_minor", "modes_overview",
		"mode_ionian", "mode_dorian", "mode_phrygian", "mode_lydian", "mode_mixolydian", "mode_aeolian", "mode_locrian",
		"parallel_relative", "pentatonic_blues", "symmetric_scales", "melodic_minor_modes", "chord_scale",
		"circle_of_fifths", "keys_related", "harmonic_functions", "diatonic_chords", "cadences", "voice_leading",
		"secondary_dominants", "borrowed_chords", "modulations", "substitutions", "phrase_melody",
		"rhythm_basics", "note_values", "syncopation_groove", "tempo_bpm", "harmonic_rhythm",
		"guitar_tab", "guitar_shapes", "guitar_melody", "capo_transpose",
		"ear_training", "solfeggio", "practice_app", "sources"
	]
	for article_id in expected_ids:
		_ok(HelpContent.has_article(article_id), "статья существует: " + article_id)

	var chapters = HelpContent.chapters()
	var seen_ids = {}
	var links_ok = true
	var text_ok = true
	for chapter in chapters:
		var chapter_id = str(chapter["id"])
		if seen_ids.has("chapter:" + chapter_id):
			links_ok = false
			_ok(false, "дубликат главы: " + chapter_id)
		seen_ids["chapter:" + chapter_id] = true
		if str(chapter["title"]) == "" or chapter["articles"].is_empty():
			text_ok = false
			_ok(false, "пустая глава: " + chapter_id)
		for article in chapter["articles"]:
			var article_id = str(article["id"])
			if seen_ids.has(article_id):
				links_ok = false
				_ok(false, "дубликат статьи: " + article_id)
			seen_ids[article_id] = true
			if str(article["title"]) == "" or str(article["body"]).length() < 80:
				text_ok = false
				_ok(false, "пустая или слишком короткая статья: " + article_id)
			var parsed = HelpLink.parse_markup(str(article["body"]))
			for target_id in parsed["link_ids"]:
				if not HelpContent.has_article(str(target_id)):
					links_ok = false
					_ok(false, "битая ссылка %s в статье %s" % [str(target_id), article_id])
			if str(parsed["plain_text"]).find("[[") >= 0:
				links_ok = false
				_ok(false, "неразобранная ссылка в статье " + article_id)
	_ok(links_ok, "все ссылки справки ведут на существующие статьи")
	_ok(text_ok, "все главы и статьи справки заполнены")
	_eq(HelpContent.chapters().size(), 10, "10 глав справки")
	_eq(HelpContent.article_ids("ru").size(), 66, "66 статей справки (RU)")

	var ru_ids_sorted = HelpContent.article_ids("ru")
	ru_ids_sorted.sort()
	var en_ids_sorted = HelpContent.article_ids("en")
	en_ids_sorted.sort()
	_eq(HelpContent.article_ids("en").size(), 66, "66 статей справки (EN)")
	_eq_arr(en_ids_sorted, ru_ids_sorted, "ID статей EN совпадают с RU")
	_eq(HelpContent.chapters("en").size(), 10, "10 глав справки (EN)")
	var en_ok = true
	for article_id in expected_ids:
		if not HelpContent.has_article(article_id, "en"):
			en_ok = false
			_ok(false, "EN-статья существует: " + article_id)
	_ok(en_ok, "все статьи справки есть на английском")
	for code in ["ru", "en"]:
		var lang_ids = {}
		for chapter in HelpContent.chapters(code):
			var chapter_id = str(chapter["id"])
			if lang_ids.has("chapter:" + chapter_id):
				_ok(false, "дубликат главы (%s): %s" % [code, chapter_id])
			lang_ids["chapter:" + chapter_id] = true
			if str(chapter["title"]) == "" or chapter["articles"].is_empty():
				_ok(false, "пустая глава (%s): %s" % [code, chapter_id])
			if code == "en" and _has_cyrillic(str(chapter["title"])):
				_ok(false, "кириллица в EN-названии главы: " + chapter_id)
			for article in chapter["articles"]:
				var article_id = str(article["id"])
				if lang_ids.has(article_id):
					_ok(false, "дубликат статьи (%s): %s" % [code, article_id])
				lang_ids[article_id] = true
				if str(article["title"]) == "" or str(article["body"]).length() < 80:
					_ok(false, "пустая или короткая статья (%s): %s" % [code, article_id])
				if code == "en" and (_has_cyrillic(str(article["title"])) or _has_cyrillic(str(article["body"]))):
					_ok(false, "кириллица в EN-статье: " + article_id)
				var parsed = HelpLink.parse_markup(str(article["body"]))
				for target_id in parsed["link_ids"]:
					if not HelpContent.has_article(str(target_id), code):
						_ok(false, "битая ссылка (%s) %s в статье %s" % [code, str(target_id), article_id])
				if str(parsed["plain_text"]).find("[[") >= 0:
					_ok(false, "неразобранная ссылка (%s) в статье %s" % [code, article_id])
	_ok(not _has_cyrillic(HelpReference.interval_table_text("en")), "EN-таблица интервалов без кириллицы")
	_ok(not _has_cyrillic(HelpReference.modes_table_text("en")), "EN-таблица ладов без кириллицы")
	_ok(not _has_cyrillic(HelpReference.circle_table_text("en")), "EN-таблица круга без кириллицы")
	_ok(not _has_cyrillic(HelpReference.triad_table_text("en")), "EN-таблица трезвучий без кириллицы")
	_ok(not _has_cyrillic(HelpReference.seventh_table_text("en")), "EN-таблица септаккордов без кириллицы")

	var parsed_sample = HelpLink.parse_markup("Текст [[chord_basics|аккорд]] и [b][[triads|трезвучие]][/b].")
	_eq_arr(parsed_sample["link_ids"], ["chord_basics", "triads"], "parse_markup: id ссылок")
	_eq(str(parsed_sample["plain_text"]), "Текст аккорд и [b]трезвучие[/b].", "parse_markup: текст без разметки")
	var sample_bb = HelpLink.compose_bbcode(parsed_sample["segments"], "ffffff", "5b9cf5", 1)
	_ok(sample_bb.find("[url=1]") >= 0 and sample_bb.find("[color=#5b9cf5]") >= 0, "compose_bbcode: подсветка ссылки")
	var auto_markup = HelpLink.markup_from_plain("Мажорный аккорд и большая терция.", {"аккорд": "chord_basics", "большая терция": "interval_third"})
	var auto_parsed = HelpLink.parse_markup(auto_markup)
	_eq_arr(auto_parsed["link_ids"], ["chord_basics", "interval_third"], "markup_from_plain: ссылки")
	_eq(str(auto_parsed["plain_text"]), "Мажорный аккорд и большая терция.", "markup_from_plain: текст сохранён")

	var expected_intervals = {"ч.1": 0, "м.2": 1, "б.2": 2, "м.3": 3, "б.3": 4, "ч.4": 5, "ув.4": 6, "ум.5": 6, "ч.5": 7, "ув.5": 8, "м.6": 8, "б.6": 9, "ум.7": 9, "м.7": 10, "б.7": 11, "ч.8": 12}
	_eq(HelpReference.INTERVALS.size(), 16, "16 простых интервалов в справочнике")
	var intervals_ok = true
	for item in HelpReference.INTERVALS:
		var short_name = str(item["short"])
		if not expected_intervals.has(short_name) or int(expected_intervals[short_name]) != int(item["semitones"]):
			intervals_ok = false
			_ok(false, "неверные полутоны для " + short_name)
	_ok(intervals_ok, "полутоны интервалов согласованы")

	var modes_ok = true
	_eq(HelpReference.MODES_TABLE.size(), 7, "7 ладов в справочнике")
	for item in HelpReference.MODES_TABLE:
		var mode_data = MusicData.mode_by_id(str(item["id"]))
		if item["intervals"] != mode_data["intervals"] or str(item["formula"]) != str(mode_data["formula"]):
			modes_ok = false
			_ok(false, "формула/интервалы лада расходятся с MusicData: " + str(item["id"]))
	_ok(modes_ok, "таблица ладов согласована с MusicData")
	for item in HelpReference.TRIAD_FORMULAS:
		_eq_arr(item["intervals"], MusicData.chord_by_id(str(item["id"]))["intervals"], "трезвучие " + str(item["id"]))
	for item in HelpReference.SEVENTH_FORMULAS:
		if MusicData.has_chord(str(item["id"])):
			_eq_arr(item["intervals"], MusicData.chord_by_id(str(item["id"]))["intervals"], "септаккорд " + str(item["id"]))
		else:
			_eq(item["intervals"].size(), 4, "четыре тона у " + str(item["id"]))

	_eq_arr(HelpReference.SHARP_ORDER, ["F", "C", "G", "D", "A", "E", "B"], "порядок диезов")
	_eq_arr(HelpReference.FLAT_ORDER, ["B", "E", "A", "D", "G", "C", "F"], "порядок бемолей")
	_eq(HelpReference.CIRCLE_TABLE.size(), 15, "15 тональностей в круге")
	var circle_ok = true
	for item in HelpReference.CIRCLE_TABLE:
		var count = int(item["count"])
		var major_pc = int(item["major_pc"])
		var minor_pc = int(item["minor_pc"])
		if posmod(major_pc - 7 * count, 12) != 0:
			circle_ok = false
			_ok(false, "неверная тоника мажора в круге: " + str(item["major"]))
		if minor_pc != posmod(major_pc - 3, 12):
			circle_ok = false
			_ok(false, "неверный параллельный минор: " + str(item["minor"]))
	_ok(circle_ok, "кварто-квинтовый круг согласован")
	_eq(HelpReference.accidentals_label(7), "7#", "7 диезов")
	_eq(HelpReference.accidentals_label(-3), "3b", "3 бемоля")

func _test_localization() -> void:
	print("--- Локализация ---")
	Loc.set_language("ru")
	_eq(Loc.t("Да", "Yes"), "Да", "Loc.tr: русский")
	_eq(Loc.t("Шагов: {n}", "Steps: {n}", {"n": 3}), "Шагов: 3", "Loc.tr: подстановка RU")
	_eq(Loc.field({"name": "Мажорный", "name_en": "Major"}, "name"), "Мажорный", "Loc.field: русский")
	_eq(Loc.interval_name("чистая квинта"), "чистая квинта", "Loc.interval_name: русский")
	_eq(Theory.note_label(1, false), "До-диез (C#)", "RU: диезная нота")

	Loc.set_language("en")
	_eq(Loc.t("Да", "Yes"), "Yes", "Loc.tr: английский")
	_eq(Loc.t("Шагов: {n}", "Steps: {n}", {"n": 3}), "Steps: 3", "Loc.tr: подстановка EN")
	_eq(Loc.field({"name": "Мажорный", "name_en": "Major"}, "name"), "Major", "Loc.field: английский")
	_eq(Loc.interval_name("чистая квинта"), "perfect fifth", "Loc.interval_name: английский")
	_eq(Theory.note_label(1, false), "C#", "EN: диезная нота")
	_eq(Theory.note_label(1, true), "Db", "EN: бемольная нота")
	_eq(Theory.inversion_name(1), "1st inversion", "EN: 1-е обращение")
	_eq(Theory.inversion_name(3), "3rd inversion", "EN: 3-е обращение")
	_eq(Theory.semitones_text(1), "1 semitone", "EN: 1 полутон")
	_eq(Theory.semitones_text(2), "2 semitones", "EN: 2 полутона")
	_eq(Theory.chord_tone_role("major", 0), "root", "EN: роль root")
	_eq(Theory.chord_tone_role("major", 1), "third", "EN: роль third")
	_eq(Theory.chord_tone_role("major", 2), "fifth", "EN: роль fifth")
	_eq(Theory.chord_tone_role("maj7", 3), "seventh", "EN: роль seventh")
	_eq(Theory.interval_short("большая терция"), "M3", "EN: краткость б.3")
	_eq(Theory.interval_short("чистая квинта"), "P5", "EN: краткость ч.5")
	_eq(Theory.interval_display("большая терция"), "major third", "EN: отображение б.3")
	_eq(Theory.mode_label(0, "dorian", false), "C Dorian", "EN: метка лада")
	_eq(Theory.mode_full_title("ionian"), "Ionian (natural major)", "EN: полное имя ионийского")
	_ok(_has_cyrillic(Theory.mode_diff_details(0, "dorian", false)) == false, "EN: описание отличий лада без кириллицы")

	var chord = MusicData.chord_by_id("major")
	var mode = MusicData.mode_by_id("dorian")
	_eq(Loc.field(chord, "name"), "Major", "EN: имя аккорда")
	_eq(Loc.field(chord, "desc_help"), str(chord["desc_help_en"]), "EN: справка аккорда")
	_eq(Loc.field(mode, "name"), "Dorian", "EN: имя лада")
	_eq(Loc.field(mode, "mood"), str(mode["mood_en"]), "EN: настроение лада")
	var data_en_ok = true
	for chord_item in MusicData.CHORD_TYPES:
		if Loc.field(chord_item, "name") == "" or Loc.field(chord_item, "desc") == "" or Loc.field(chord_item, "desc_help") == "":
			data_en_ok = false
			_ok(false, "EN-поля аккорда: " + str(chord_item["id"]))
	for mode_item in MusicData.MODES:
		if Loc.field(mode_item, "name") == "" or Loc.field(mode_item, "short") == "" or Loc.field(mode_item, "mood") == "":
			data_en_ok = false
			_ok(false, "EN-поля лада: " + str(mode_item["id"]))
	_ok(data_en_ok, "EN-поля аккордов и ладов заполнены")

	var evaluation = Recommendations.evaluate_modes(0, "major")
	_ok(not evaluation["fits"].is_empty(), "EN: есть подходящие лады")
	if not evaluation["fits"].is_empty():
		var fit_reason = Recommendations.fit_reason(evaluation["fits"][0], false)
		_ok(fit_reason.length() > 0 and not _has_cyrillic(fit_reason), "EN: причина совпадения лада без кириллицы")
	var rows = Recommendations.degree_rows(0, "ionian")
	for row in rows:
		if _has_cyrillic(str(row["role_label"])) or _has_cyrillic(str(row["reason"])):
			_ok(false, "EN: роль/причина ступени без кириллицы: " + str(row["degree"]))
	var cadences = Recommendations.cadence_suggestions(0, "ionian", false)
	_ok(not cadences.is_empty(), "EN: есть варианты завершения")
	for cand in cadences:
		if _has_cyrillic(str(cand["strength"])) or _has_cyrillic(str(cand["reason"])):
			_ok(false, "EN: каденция без кириллицы: " + str(cand["numerals"]))
	var scale = Theory.scale_pcs(0, "ionian")
	var stable_status = Recommendations.step_status(0, [0, 4, 7], scale)
	var tension_status = Recommendations.step_status(2, [0, 4, 7], scale)
	var outside_status = Recommendations.step_status(1, [0, 4, 7], scale)
	_ok(not _has_cyrillic(str(stable_status["label"]) + str(stable_status["detail"])), "EN: статус stable без кириллицы")
	_ok(not _has_cyrillic(str(tension_status["label"]) + str(tension_status["detail"])), "EN: статус tension без кириллицы")
	_ok(not _has_cyrillic(str(outside_status["label"]) + str(outside_status["detail"])), "EN: статус outside без кириллицы")

	Loc.set_language("ru")
	_eq(Loc.language, "ru", "язык восстановлен на русский")

func _check_position(midi: int, expected_string: int, expected_fret: int, label: String) -> void:
	var pos = Guitar.melody_position(midi)
	_eq(int(pos.get("string", -1)), expected_string, label + ": струна")
	_eq(int(pos.get("fret", -1)), expected_fret, label + ": лад")

func _test_guitar() -> void:
	print("--- Гитара ---")
	var expected_major = {
		0: [-1, 3, 2, 0, 1, 0],
		2: [-1, -1, 0, 2, 3, 2],
		4: [0, 2, 2, 1, 0, 0],
		5: [1, 3, 3, 2, 1, 1],
		7: [3, 2, 0, 0, 0, 3],
		9: [-1, 0, 2, 2, 2, 0],
		10: [-1, 1, 3, 3, 3, 1],
		11: [-1, 2, 4, 4, 4, 2]
	}
	for root in expected_major.keys():
		_eq_arr(Guitar.fingering(int(root), "major"), expected_major[root], "major pc %d" % int(root))
	var expected_minor = {
		2: [-1, -1, 0, 2, 3, 1],
		4: [0, 2, 2, 0, 0, 0],
		7: [3, 1, 0, 0, 3, 3],
		9: [-1, 0, 2, 2, 1, 0]
	}
	for root in expected_minor.keys():
		_eq_arr(Guitar.fingering(int(root), "minor"), expected_minor[root], "minor pc %d" % int(root))
	_eq_arr(Guitar.fingering(0, "dim"), [2, 3, 1, -1, -1, -1], "Cdim fingering")

	var shapes_ok = true
	for root in range(12):
		for quality in ["major", "minor", "dim"]:
			var shape = Guitar.fingering(root, quality)
			if shape.size() != 6:
				shapes_ok = false
				_ok(false, "форма %s:%d должна иметь 6 струн" % [quality, root])
				continue
			var chord_pcs = Theory.chord_pcs(root, quality)
			var sounding = []
			for string_index in range(6):
				var fret = int(shape[string_index])
				if fret < -1 or fret > 8:
					shapes_ok = false
					_ok(false, "форма %s:%d: лад %d вне диапазона -1..8" % [quality, root, fret])
				if fret >= 0:
					var pc = posmod(int(Guitar.OPEN_PC[string_index]) + fret, 12)
					sounding.append(pc)
					if not (pc in chord_pcs):
						shapes_ok = false
						_ok(false, "форма %s:%d: посторонняя нота pc %d" % [quality, root, pc])
			for tone in chord_pcs:
				if not (int(tone) in sounding):
					shapes_ok = false
					_ok(false, "форма %s:%d: нет тона pc %d" % [quality, root, int(tone)])
	_ok(shapes_ok, "все 36 форм корректны: 6 струн, лады -1..8, только ноты аккорда, все тоны на месте")

	_check_position(64, 1, 0, "MIDI 64")
	_check_position(60, 2, 1, "MIDI 60")
	_check_position(59, 2, 0, "MIDI 59")
	_check_position(48, 5, 3, "MIDI 48")
	_check_position(76, 1, 12, "MIDI 76")
	_ok(Guitar.melody_position(77).is_empty(), "MIDI 77 не играется на первых 12 ладах")
	_ok(Guitar.melody_position(84).is_empty(), "MIDI 84 не играется на первых 12 ладах")
	_ok(Guitar.melody_position(85).is_empty(), "MIDI 85 не играется на первых 12 ладах")
	_ok(Guitar.melody_position(94).is_empty(), "MIDI 94 не играется на первых 12 ладах")
	_ok(Guitar.melody_position(39).is_empty(), "MIDI 39 ниже диапазона гитары")

func _catalog_has_shape(infos: Array, shape: Array) -> bool:
	var key = Guitar.shape_key(shape)
	for info in infos:
		if str(info["key"]) == key:
			return true
	return false

func _average_shape_center(selection: Array) -> float:
	var total = 0.0
	var count = 0
	for item in selection:
		if item is Dictionary and not item.is_empty():
			total += float(item["center"])
			count += 1
	if count == 0:
		return 0.0
	return total / float(count)

func _test_guitar_shapes() -> void:
	print("--- Аппликатуры гитары ---")
	var qualities = ["major", "minor", "dim", "aug", "sus2", "sus4", "7", "maj7", "m7", "m7b5", "dim7"]
	var catalog_ok = true
	for root in range(12):
		for quality in qualities:
			var infos = Guitar.shapes_for(root, quality)
			if infos.is_empty():
				catalog_ok = false
				_ok(false, "нет аппликатур: %s pc %d" % [quality, root])
				continue
			var chord_pcs = Theory.chord_pcs(root, quality)
			var seen = {}
			for info in infos:
				var shape: Array = info["shape"]
				if shape.size() != 6:
					catalog_ok = false
					_ok(false, "форма %s:%d должна иметь 6 струн" % [quality, root])
					continue
				if seen.has(str(info["key"])):
					catalog_ok = false
					_ok(false, "дубликат формы %s:%d %s" % [quality, root, str(info["key"])])
				seen[str(info["key"])] = true
				var sounding = 0
				var present = {}
				for string_index in range(6):
					var fret = int(shape[string_index])
					if fret < -1 or fret > Guitar.MAX_FRET:
						catalog_ok = false
						_ok(false, "форма %s:%d: лад %d вне диапазона -1..12" % [quality, root, fret])
					if fret >= 0:
						sounding += 1
						var pc = posmod(int(Guitar.OPEN_PC[string_index]) + fret, 12)
						present[pc] = true
						if not (pc in chord_pcs):
							catalog_ok = false
							_ok(false, "форма %s:%d: посторонняя нота pc %d" % [quality, root, pc])
				if sounding < 3:
					catalog_ok = false
					_ok(false, "форма %s:%d: меньше 3 звучащих струн" % [quality, root])
				for tone in chord_pcs:
					if not present.has(int(tone)):
						catalog_ok = false
						_ok(false, "форма %s:%d: нет тона pc %d" % [quality, root, int(tone)])
	_ok(catalog_ok, "все 132 формы (12 тоник × 11 типов) корректны и непусты")

	var c_major = Guitar.shapes_for(0, "major")
	_ok(_catalog_has_shape(c_major, [-1, 3, 2, 0, 1, 0]), "C major: открытая x32010")
	_ok(_catalog_has_shape(c_major, [3, 3, 2, 0, 1, 0]), "C major: обращение C/G 332010")
	_ok(_catalog_has_shape(Guitar.shapes_for(4, "major"), [0, 2, 2, 1, 0, 0]), "E major: 022100")
	_ok(_catalog_has_shape(Guitar.shapes_for(9, "major"), [-1, 0, 2, 2, 2, 0]), "A major: x02220")
	_ok(_catalog_has_shape(Guitar.shapes_for(2, "major"), [-1, -1, 0, 2, 3, 2]), "D major: xx0232")
	_ok(_catalog_has_shape(Guitar.shapes_for(7, "major"), [3, 2, 0, 0, 0, 3]), "G major: 320003")
	_ok(_catalog_has_shape(Guitar.shapes_for(5, "major"), [1, 3, 3, 2, 1, 1]), "F major: баррэ 133211")
	_eq(Guitar.shape_label([-1, 3, 2, 0, 1, 0]), "x-3-2-0-1-0", "подпись формы")

	var prog = [
		{"root_pc": 0, "quality_id": "major"},
		{"root_pc": 7, "quality_id": "major"},
		{"root_pc": 9, "quality_id": "minor"},
		{"root_pc": 5, "quality_id": "major"}
	]
	var low_shapes = Guitar.choose_shapes(prog, "low", {})
	var high_shapes = Guitar.choose_shapes(prog, "high", {})
	var auto_shapes = Guitar.choose_shapes(prog, "auto", {})
	var all_selected = true
	for selection in [low_shapes, high_shapes, auto_shapes]:
		if selection.size() != prog.size():
			all_selected = false
		for item in selection:
			if not (item is Dictionary) or item.is_empty():
				all_selected = false
	_ok(all_selected, "выбор аппликатур заполняет все шаги прогрессии")
	_ok(_average_shape_center(low_shapes) < _average_shape_center(high_shapes), "режим low выбирает более низкие позиции, чем high")

	var with_rest = [
		{},
		{"root_pc": 0, "quality_id": "major"},
		{},
		{"root_pc": 7, "quality_id": "major"}
	]
	var rest_result = Guitar.choose_shapes(with_rest, "auto", {})
	_ok(rest_result[0].is_empty() and rest_result[2].is_empty(), "пустые шаги не получают форму")
	_ok(not rest_result[1].is_empty() and not rest_result[3].is_empty(), "шаги с аккордами получают форму при пустых шагах рядом")

	var manual_infos = Guitar.shapes_for(0, "major")
	var manual_choice: Array = manual_infos[manual_infos.size() - 1]["shape"]
	var manual_result = Guitar.choose_shapes([{"root_pc": 0, "quality_id": "major"}], "auto", {0: manual_choice})
	_eq_arr(manual_result[0]["shape"], manual_choice, "ручная аппликатура выбирается точно")
	var invalid_result = Guitar.choose_shapes([{"root_pc": 0, "quality_id": "major"}], "auto", {0: [-1, -1, -1, -1, -1, -1]})
	_ok(not invalid_result[0].is_empty(), "недопустимая ручная форма игнорируется")

func _check_sample_resolve(midi: int, expected_string_index: int, expected_fret: int, expected_pitch: float, label: String) -> void:
	var resolved = GuitarSampleBank.resolve_midi(midi)
	_eq(int(resolved["string_index"]), expected_string_index, label + ": string_index")
	_eq(int(resolved["fret"]), expected_fret, label + ": fret")
	_approx(float(resolved["pitch_scale"]), expected_pitch, label + ": pitch_scale")

func _test_guitar_samples() -> void:
	print("--- Гитарные сэмплы ---")
	_eq(GuitarSampleBank.filename_for_position(0, 0), "E0.wav", "E2: открытая струна")
	_eq(GuitarSampleBank.filename_for_position(0, 12), "E12.wav", "E2: 12-й лад")
	_eq(GuitarSampleBank.filename_for_position(1, 0), "0.wav", "A2: открытая струна")
	_eq(GuitarSampleBank.filename_for_position(5, 12), "12.wav", "E4: 12-й лад")
	_eq(GuitarSampleBank.filename_for_position(6, 0), "", "неверный индекс струны")
	_eq(GuitarSampleBank.filename_for_position(0, 13), "", "лад выше 12")
	_eq(GuitarSampleBank.filename_for_position(0, -1), "", "отрицательный лад")

	var seen = {}
	var all_exist = true
	for string_index in range(6):
		for fret in range(13):
			var path = GuitarSampleBank.path_for_position(string_index, fret)
			if seen.has(path):
				all_exist = false
				_ok(false, "дубликат пути сэмпла: " + path)
			seen[path] = true
			if path == "" or not FileAccess.file_exists(path):
				all_exist = false
				_ok(false, "нет файла сэмпла: " + path)
	_eq(seen.size(), 78, "78 гитарных сэмплов (6 струн × 13 ладов)")
	_ok(all_exist, "все гитарные сэмплы существуют в tone/guitar")
	_check_sample_resolve(40, 0, 0, 1.0, "resolve 40")
	_check_sample_resolve(64, 5, 0, 1.0, "resolve 64")
	_check_sample_resolve(76, 5, 12, 1.0, "resolve 76")
	_check_sample_resolve(60, 4, 1, 1.0, "resolve 60")
	_check_sample_resolve(48, 1, 3, 1.0, "resolve 48")
	_check_sample_resolve(77, 5, 12, pow(2.0, 1.0 / 12.0), "resolve 77")
	_check_sample_resolve(39, 0, 0, pow(2.0, -1.0 / 12.0), "resolve 39")
	_check_sample_resolve(88, 5, 12, 2.0, "resolve 88")
	var pos40 = GuitarSampleBank.position_for_midi(40)
	_eq(int(pos40.get("string_index", -1)), 0, "position 40: string_index")
	_eq(int(pos40.get("fret", -1)), 0, "position 40: fret")
	var pos64 = GuitarSampleBank.position_for_midi(64)
	_eq(int(pos64.get("string_index", -1)), 5, "position 64: string_index")
	_eq(int(pos64.get("fret", -1)), 0, "position 64: fret")
	var pos76 = GuitarSampleBank.position_for_midi(76)
	_eq(int(pos76.get("string_index", -1)), 5, "position 76: string_index")
	_eq(int(pos76.get("fret", -1)), 12, "position 76: fret")
	_ok(GuitarSampleBank.position_for_midi(77).is_empty(), "position 77: точной позиции нет")
	_ok(GuitarSampleBank.position_for_midi(39).is_empty(), "position 39: точной позиции нет")

func _check_resolve(midi: int, expected_source: int, expected_pitch: float, label: String) -> void:
	var resolved = SampleBank.resolve_midi(midi)
	_eq(int(resolved["source_midi"]), expected_source, label + ": source_midi")
	_approx(float(resolved["pitch_scale"]), expected_pitch, label + ": pitch_scale")

func _test_samples() -> void:
	print("--- Сэмплы ---")
	_eq(SampleBank.filename_for_midi(48), "31.wav", "MIDI 48 -> 31.wav")
	_eq(SampleBank.filename_for_midi(59), "312.wav", "MIDI 59 -> 312.wav")
	_eq(SampleBank.filename_for_midi(60), "41.wav", "MIDI 60 -> 41.wav")
	_eq(SampleBank.filename_for_midi(72), "51.wav", "MIDI 72 -> 51.wav")
	_eq(SampleBank.filename_for_midi(73), "52.wav", "MIDI 73 -> 52.wav")
	_eq(SampleBank.filename_for_midi(83), "512.wav", "MIDI 83 -> 512.wav")
	_eq(SampleBank.filename_for_midi(47), "", "MIDI 47 вне диапазона")
	_eq(SampleBank.filename_for_midi(84), "", "MIDI 84 вне диапазона")
	_check_resolve(48, 48, 1.0, "resolve 48")
	_check_resolve(60, 60, 1.0, "resolve 60")
	_check_resolve(83, 83, 1.0, "resolve 83")
	_check_resolve(84, 72, 2.0, "resolve 84")
	_check_resolve(94, 82, 2.0, "resolve 94")
	_check_resolve(47, 59, 0.5, "resolve 47")

	var seen = {}
	var all_exist = true
	for midi in range(48, 84):
		var file_name = SampleBank.filename_for_midi(midi)
		if seen.has(file_name):
			all_exist = false
			_ok(false, "дубликат имени сэмпла " + file_name)
		seen[file_name] = true
		if not FileAccess.file_exists("res://tone/" + file_name):
			all_exist = false
			_ok(false, "нет файла res://tone/" + file_name)
	_eq(seen.size(), 36, "36 уникальных имён сэмплов")
	_ok(all_exist, "все 36 файлов сэмплов существуют")
