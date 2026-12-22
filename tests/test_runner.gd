extends SceneTree

const MusicData = preload("res://scripts/music/music_data.gd")
const Theory = preload("res://scripts/music/theory.gd")
const Recommendations = preload("res://scripts/music/recommendations.gd")
const PhraseModel = preload("res://scripts/music/phrase_model.gd")
const ToneSynth = preload("res://scripts/audio/tone_synth.gd")

var _passed := 0
var _failed := 0

func _initialize() -> void:
	_test_theory()
	_test_compatibility()
	_test_degrees()
	_test_phrase()
	_test_audio()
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

func _test_phrase() -> void:
	print("--- Фраза ---")
	var p = PhraseModel.new()
	_eq(p.bars, 4, "4 такта")
	_eq(p.beats, 4, "4 доли")
	_ok(not p.has_content(), "новая фраза пуста")
	_eq(p.get_chord_degree(0), -1, "пустой аккорд такта")
	_eq(p.get_melody(0, 0), -1, "пустая мелодия")

	p.set_chord(0, 0)
	p.set_melody(0, 0, 4)
	p.set_melody(0, 1, 5)
	p.set_melody(0, 2, 1)
	_ok(p.has_content(), "фраза заполнена")
	_eq_arr(p.get_chord_pcs(0, 0, "ionian"), [0, 4, 7], "get_chord_pcs C major")
	_eq_arr(p.chord_midis(0, "ionian", 0), [48, 52, 55], "MIDI C major в 3-й октаве")
	_eq_arr(p.chord_midis(0, "lydian", 3), [54, 57, 60], "F#dim в C Lydian")
	_eq_arr(p.chord_midis(0, "ionian", 3), [53, 57, 60], "F major в C Ionian")

	var events = p.to_events(0, "ionian")
	_eq(events.size(), 4, "события: аккорд и три ноты")
	_eq(events[0]["part"], "chord", "первое событие — аккорд")
	_eq(float(events[0]["beat"]), 0.0, "аккорд начинается с начала такта")
	_eq(float(events[0]["duration"]), 4.0, "аккорд длится 4 доли")
	_eq_arr(events[0]["midi"], [48, 52, 55], "MIDI аккорда")
	_eq(events[1]["part"], "melody", "второе событие — мелодия")
	_eq(float(events[1]["beat"]), 0.0, "мелодия на первой доле")
	_eq_arr(events[1]["midi"], [64], "MIDI E4")
	_eq_arr(events[2]["midi"], [65], "MIDI F4")
	_eq_arr(events[3]["midi"], [61], "MIDI C#4")

	var scale_c = Theory.scale_pcs(0, "ionian")
	var chord_c = [0, 4, 7]
	_eq(str(Recommendations.beat_status(4, chord_c, scale_c)["key"]), "stable", "E в C major — устойчиво")
	_eq(str(Recommendations.beat_status(5, chord_c, scale_c)["key"]), "tension", "F в C major — напряжение")
	_eq(str(Recommendations.beat_status(1, chord_c, scale_c)["key"]), "outside", "C# в C Ionian — вне лада")
	_eq(str(Recommendations.beat_status(-1, chord_c, scale_c)["key"]), "rest", "пауза")
	_eq(str(Recommendations.beat_status(5, [], scale_c)["key"]), "no_chord", "нота без аккорда — нет аккорда")

	var analysis = Recommendations.analyze_phrase(p, 0, "ionian")
	var counts = analysis["bar_counts"][0]
	_eq(int(counts["stable"]), 1, "такт 1: одна устойчивая нота")
	_eq(int(counts["tension"]), 1, "такт 1: одна напряжённая нота")
	_eq(int(counts["outside"]), 1, "такт 1: одна нота вне лада")
	_eq(int(counts["rest"]), 1, "такт 1: одна пауза")

	# Смена лада: аккорды пересчитываются по ступеням, мелодия сохраняется.
	p.set_melody(0, 3, 6)
	var lydian_scale = Theory.scale_pcs(0, "lydian")
	_ok(not (5 in lydian_scale), "F не входит в C Lydian")
	_ok(6 in lydian_scale, "F# входит в C Lydian")
	_eq(p.get_melody(0, 1), 5, "мелодия F сохранена после смены лада")
	_eq_arr(p.get_chord_pcs(0, 0, "lydian"), [0, 4, 7], "аккорд I ступени остался C major в Lydian")
	var analysis_lydian = Recommendations.analyze_phrase(p, 0, "lydian")
	_eq(int(analysis_lydian["bar_counts"][0]["outside"]), 2, "в C Lydian две ноты вне лада (C#, F)")
	_eq(int(analysis_lydian["bar_counts"][0]["stable"]), 1, "в C Lydian одна устойчивая нота (E)")
	_eq(int(analysis_lydian["bar_counts"][0]["tension"]), 1, "в C Lydian одна нота лада вне аккорда (F#)")

	p.clear()
	_ok(not p.has_content(), "очистка фразы")
	_eq(p.to_events(0, "ionian").size(), 0, "у пустой фразы нет событий")

func _test_audio() -> void:
	print("--- Звук ---")
	var empty = ToneSynth.render([], 120.0)
	_ok(empty != null and empty.data.is_empty(), "пустые события дают пустой поток")
	var no_tempo = ToneSynth.render([{"beat": 0.0, "duration": 1.0, "midi": [69]}], 0.0)
	_ok(no_tempo != null and no_tempo.data.is_empty(), "нулевой темп даёт пустой поток")

	var events = [{"beat": 0.0, "duration": 1.0, "midi": [69], "part": "note"}]
	var stream = ToneSynth.render(events, 120.0)
	_ok(stream != null and not stream.data.is_empty(), "рендер одного события не пуст")
	if stream != null:
		_eq(stream.format, AudioStreamWAV.FORMAT_16_BITS, "формат 16 бит")
		_eq(stream.mix_rate, 22050, "частота 22050")
		_ok(not stream.stereo, "моно")
		_ok(stream.data.size() >= 26000 and stream.data.size() <= 26800, "длина WAV около 0.6 c")
		var max_abs = 0
		var frames = int(stream.data.size() / 2)
		for i in range(frames):
			var sample = stream.data.decode_s16(i * 2)
			if absi(sample) > max_abs:
				max_abs = absi(sample)
		_ok(max_abs > 1000, "в потоке есть слышимый сигнал")
		_ok(max_abs <= 32767, "сэмплы в пределах 16 бит")

	var chord = ToneSynth.render([{"beat": 0.0, "duration": 2.0, "midi": [48, 52, 55], "part": "chord"}], 60.0)
	_ok(chord != null and not chord.data.is_empty(), "аккорд из трёх нот рендерится")
	if chord != null:
		var max_chord = 0
		for i in range(int(chord.data.size() / 2)):
			var s = chord.data.decode_s16(i * 2)
			if absi(s) > max_chord:
				max_chord = absi(s)
		_ok(max_chord > 1000 and max_chord <= 32767, "аккорд не пуст и не перегружен")
