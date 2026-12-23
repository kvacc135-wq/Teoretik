extends RefCounted

const MusicData = preload("res://scripts/music/music_data.gd")
const Theory = preload("res://scripts/music/theory.gd")
const Loc = preload("res://scripts/i18n/loc.gd")

static func _role_label(key: String) -> String:
	if key == "stable":
		return Loc.t("Устойчивость", "Stable")
	if key == "unstable":
		return Loc.t("Условная опора", "Conditional anchor")
	if key == "tension":
		return Loc.t("Напряжение", "Tension")
	if key == "movement":
		return Loc.t("Движение", "Motion")
	if key == "color":
		return Loc.t("Краска", "Color")
	return key

# --- Совместимость аккорда и лада ---

static func _make_fit(tonic_pc: int, root_pc: int, mode: Dictionary, chord_pcs: Array, order: int) -> Dictionary:
	var scale = Theory.scale_pcs(tonic_pc, str(mode["id"]))
	var matched = 0
	var missing = []
	for pc in chord_pcs:
		if (int(pc) in scale):
			matched += 1
		else:
			missing.append(int(pc))
	var total = chord_pcs.size()
	var full = matched == total
	var degree = -1
	for i in range(scale.size()):
		if int(scale[i]) == root_pc:
			degree = i
			break
	var aligned = tonic_pc == root_pc
	var tier = "partial"
	if full:
		if aligned:
			tier = "fits"
		else:
			tier = "shifted"
	var coverage = 0.0
	if total > 0:
		coverage = float(matched) / float(total)
	return {
		"mode_id": str(mode["id"]),
		"tonic_pc": tonic_pc,
		"root_pc": root_pc,
		"degree": degree,
		"matched": matched,
		"total": total,
		"coverage": coverage,
		"missing": missing,
		"chord_pcs": chord_pcs.duplicate(),
		"full": full,
		"aligned": aligned,
		"tier": tier,
		"mode_order": order
	}

static func _fifth_distance(root_pc: int, tonic_pc: int) -> int:
	var raw = posmod((tonic_pc - root_pc) * 7, 12)
	return mini(raw, 12 - raw)

static func _partial_before(a: Dictionary, b: Dictionary) -> bool:
	if float(a["coverage"]) != float(b["coverage"]):
		return float(a["coverage"]) > float(b["coverage"])
	return int(a["mode_order"]) < int(b["mode_order"])

static func _sort_partials(arr: Array) -> void:
	for i in range(1, arr.size()):
		var key = arr[i]
		var j = i - 1
		while j >= 0 and _partial_before(key, arr[j]):
			arr[j + 1] = arr[j]
			j -= 1
		arr[j + 1] = key

static func _shifted_before(a: Dictionary, b: Dictionary) -> bool:
	if int(a["fifth_distance"]) != int(b["fifth_distance"]):
		return int(a["fifth_distance"]) < int(b["fifth_distance"])
	if int(a["mode_order"]) != int(b["mode_order"]):
		return int(a["mode_order"]) < int(b["mode_order"])
	return int(a["degree"]) < int(b["degree"])

static func _sort_shifted(arr: Array) -> void:
	for i in range(1, arr.size()):
		var key = arr[i]
		var j = i - 1
		while j >= 0 and _shifted_before(key, arr[j]):
			arr[j + 1] = arr[j]
			j -= 1
		arr[j + 1] = key

static func evaluate_modes(root_pc: int, chord_id: String) -> Dictionary:
	var chord_pcs = Theory.chord_pcs(root_pc, chord_id)
	var fits = []
	var partials = []
	for i in range(MusicData.MODES.size()):
		var fit = _make_fit(root_pc, root_pc, MusicData.MODES[i], chord_pcs, i)
		if fit["full"]:
			fits.append(fit)
		else:
			partials.append(fit)
	_sort_partials(partials)

	var shifted = []
	for i in range(MusicData.MODES.size()):
		for tonic in range(12):
			if tonic == root_pc:
				continue
			var fit = _make_fit(tonic, root_pc, MusicData.MODES[i], chord_pcs, i)
			if fit["full"]:
				fit["fifth_distance"] = _fifth_distance(root_pc, tonic)
				shifted.append(fit)
	_sort_shifted(shifted)

	return {
		"chord_pcs": chord_pcs,
		"fits": fits,
		"partials": partials,
		"shifted": shifted
	}

static func _names(pcs: Array, flat: bool) -> Array:
	var result = []
	for pc in pcs:
		result.append(Theory.short_name(int(pc), flat))
	return result

static func fit_reason(fit: Dictionary, flat: bool = false) -> String:
	var tier = str(fit["tier"])
	var chord_names = ", ".join(_names(fit["chord_pcs"], flat))
	if tier == "fits":
		return Loc.t(
			"Все ноты аккорда ({notes}) есть в ладу; тоника лада совпадает с корнем аккорда.",
			"All chord tones ({notes}) are in the mode; the mode tonic matches the chord root.",
			{"notes": chord_names}
		)
	if tier == "partial":
		return Loc.t(
			"Не хватает нот: {notes}. Поэтому совпадение неполное.",
			"Missing notes: {notes}. So the match is partial.",
			{"notes": ", ".join(_names(fit["missing"], flat))}
		)
	var tonic_name = Theory.short_name(int(fit["tonic_pc"]), flat)
	var root_name = Theory.short_name(int(fit["root_pc"]), flat)
	var degree_name = Theory.degree_roman(int(fit["degree"]))
	return Loc.t(
		"Все ноты аккорда ({notes}) есть в ладу; аккорд здесь — {degree} ступень лада с тоникой {tonic}. Гармонический центр — нота {tonic}, а не {root}.",
		"All chord tones ({notes}) are in the mode; here the chord is the {degree} degree of the mode with tonic {tonic}. The tonal center is {tonic}, not {root}.",
		{"notes": chord_names, "degree": degree_name, "tonic": tonic_name, "root": root_name}
	)

# --- Ступени ---

static func selected_chord_matches(tonic_pc: int, mode_id: String, root_pc: int, chord_id: String) -> Array:
	var chord_pcs = Theory.chord_pcs(root_pc, chord_id)
	var result = []
	for deg in range(7):
		var triad = Theory.degree_triad(tonic_pc, mode_id, deg)
		if int(triad["root_pc"]) == root_pc and Theory.chord_pcs_equal(chord_pcs, triad["pcs"]):
			result.append(deg)
			continue
		var seventh = Theory.degree_seventh(tonic_pc, mode_id, deg)
		if int(seventh["root_pc"]) == root_pc and Theory.chord_pcs_equal(chord_pcs, seventh["pcs"]):
			result.append(deg)
	return result

static func _role(key: String, ru_reason: String, en_reason: String) -> Dictionary:
	return {"key": key, "label": _role_label(key), "reason": Loc.t(ru_reason, en_reason)}

static func _degree_role(mode: Dictionary, degree: int, triad: Dictionary) -> Dictionary:
	var iv = int(mode["intervals"][degree])
	var quality = str(triad["type"]["id"])

	if degree == 0:
		if quality == "major" or quality == "minor":
			return _role("stable", "Тонический аккорд звучит как опора: к нему удобно возвращаться. Это подсказка, а не обязательное правило.", "The tonic chord acts as home base: it is natural to return to it. This is a hint, not a mandatory rule.")
		return _role("unstable", "Тоническое трезвучие уменьшённое: опора зыбкая, лад звучит неустойчиво.", "The tonic triad is diminished: the home base is shaky and the mode sounds unstable.")

	if degree == 4:
		if iv == 7:
			if quality == "major":
				return _role("tension", "Мажорная V ступень (доминантовая краска) обычно тянет к I: в ней есть импульс к возвращению.", "A major V chord has a dominant color and usually pulls toward I: it carries an impulse to return home.")
			if quality == "minor":
				return _role("movement", "Минорная v ступень звучит мягче мажорной доминанты: движение есть, но острого тяготения меньше.", "A minor v chord sounds gentler than a major dominant: there is motion, but less sharp pull.")
			if quality == "dim":
				return _role("tension", "Уменьшённая v° ступень создаёт напряжение и просит разрешения.", "A diminished v° chord creates tension and asks for resolution.")
		if iv == 6:
			return _role("color", "V ступень на понижённой квинте (bV) — красочная, а не доминантовая: классического тяготения к I от неё ждать не стоит.", "The V chord on a lowered fifth (bV) is a color chord, not a dominant: do not expect a classical pull to I.")

	if degree == 6:
		if iv == 11 and quality == "dim":
			return _role("tension", "VII ступень — вводный тон в уменьшённом трезвучии: сильное тяготение к тонике.", "The VII chord is a diminished triad on the leading tone: it has a strong pull toward the tonic.")
		if iv == 11 and quality == "minor":
			return _role("color", "VII ступень содержит вводный тон, но трезвучие минорное: это мягкая краска, а не доминанта.", "The VII chord contains the leading tone, but it is a minor triad: a gentle color rather than a dominant.")
		if iv == 10:
			return _role("color", "VII ступень на целый тон ниже тоники (bVII): модальная седьмая, мягкое движение к I без острого вводного тона.", "The VII chord a whole step below the tonic (bVII) is a modal seventh: a smooth pull to I without a leading tone.")

	if degree == 1:
		if iv == 1:
			return _role("tension", "II ступень на полутон выше тоники (bII): полутоновое притяжение вниз, характерная напряжённая краска.", "The II chord a half step above the tonic (bII) has a semitone pull downward and a characteristic tense color.")
		if iv == 2:
			if quality == "major":
				return _role("color", "Мажорная II ступень (как в лидийском) — яркая краска; сама по себе к тонике она не тяготеет.", "A major II chord (as in Lydian) is a bright color; by itself it does not pull toward the tonic.")
			if quality == "minor":
				return _role("movement", "Минорная II ступень — типичная подготовка движения, например перед V.", "A minor II chord is a typical way to prepare motion, for example before V.")
			if quality == "dim":
				return _role("tension", "Уменьшённая II ступень (ii°) звучит неустойчиво и создаёт мягкое напряжение.", "A diminished II chord (ii°) sounds unstable and creates gentle tension.")

	if degree == 3:
		if iv == 5:
			return _role("movement", "IV ступень — субдоминантовая зона: уводит от опоры и хорошо готовит возвращение к I.", "The IV chord is the subdominant area: it moves away from the tonic and prepares a return to I.")
		if iv == 6:
			return _role("tension", "IV ступень на повышенной четвёртой (#IV, уменьшённое трезвучие) — характерная напряжённая краска лидийского лада.", "The IV chord on a raised fourth (#IV, diminished triad) is a characteristic tense color of the Lydian mode.")

	if degree == 5:
		if quality == "dim":
			return _role("tension", "VI ступень — уменьшённое трезвучие (vi°): звучит неустойчиво и создаёт мягкое напряжение.", "The VI chord is a diminished triad (vi°): it sounds unstable and creates gentle tension.")
		return _role("color", "VI ступень может дать мягкую опору или увести в сторону: её эффект сильнее зависит от окружения.", "The VI chord can give a soft support or lead away: its effect depends more on the context.")

	return _role("movement", "Ступень создаёт движение или красочный оттенок; конкретный эффект зависит от лада, ритма и соседних аккордов.", "The degree creates motion or a colorful shade; the exact effect depends on the mode, rhythm and neighboring chords.")

static func degree_rows(tonic_pc: int, mode_id: String) -> Array:
	var mode = MusicData.mode_by_id(mode_id)
	var scale = Theory.scale_pcs(tonic_pc, mode_id)
	var rows = []
	for deg in range(7):
		var triad = Theory.degree_triad(tonic_pc, mode_id, deg)
		var seventh = Theory.degree_seventh(tonic_pc, mode_id, deg)
		var role = _degree_role(mode, deg, triad)
		rows.append({
			"degree": deg,
			"roman": Theory.degree_roman(deg),
			"note_pc": int(scale[deg]),
			"triad": triad,
			"seventh": seventh,
			"role_key": role["key"],
			"role_label": role["label"],
			"reason": role["reason"]
		})
	return rows

# --- Завершения ---

static func _add_candidate(pool: Array, degrees: Array, strength: String, reason: String, tonic_pc: int, mode_id: String, flat: bool) -> void:
	for existing in pool:
		if str(existing["degrees"]) == str(degrees):
			return
	var numerals = []
	var labels = []
	var triads = []
	for deg in degrees:
		var triad = Theory.degree_triad(tonic_pc, mode_id, int(deg))
		triads.append(triad)
		numerals.append(Theory.degree_roman(int(deg)))
		labels.append(Theory.chord_symbol_from_type(int(triad["root_pc"]), triad["type"], flat))
	var final_strength = strength
	var final_reason = reason
	var tonic_type = str(Theory.degree_triad(tonic_pc, mode_id, 0)["type"]["id"])
	if tonic_type == "dim":
		final_strength = Loc.t("Условное тяготение", "Conditional pull")
		final_reason += Loc.t(" Тоника уменьшённая, поэтому тяготение условное.", " The tonic is diminished, so the pull is conditional.")
	pool.append({
		"degrees": degrees.duplicate(),
		"numerals": numerals,
		"chord_labels": labels,
		"triads": triads,
		"strength": final_strength,
		"reason": final_reason
	})

static func cadence_suggestions(tonic_pc: int, mode_id: String, flat: bool = false) -> Array:
	var mode = MusicData.mode_by_id(mode_id)
	var iv = mode["intervals"]
	var quality = []
	for deg in range(7):
		quality.append(str(Theory.degree_triad(tonic_pc, mode_id, deg)["type"]["id"]))
	var pool = []

	# Сильные простые обороты.
	if int(iv[4]) == 7 and quality[4] == "major":
		_add_candidate(pool, [4, 0], Loc.t("Сильное тяготение", "Strong pull"), Loc.t("Мажорная V ступень звучит как доминанта: она сильнее всего просит вернуться к I.", "A major V chord acts as a dominant: it asks most strongly to return to I."), tonic_pc, mode_id, flat)
	if int(iv[6]) == 11 and quality[6] == "dim":
		_add_candidate(pool, [6, 0], Loc.t("Сильное тяготение", "Strong pull"), Loc.t("VII ступень — уменьшённое трезвучие с вводным тоном: оно тесно связано с тоникой.", "The VII chord is a diminished triad with a leading tone: it is closely tied to the tonic."), tonic_pc, mode_id, flat)
	if int(iv[1]) == 1:
		_add_candidate(pool, [1, 0], Loc.t("Полутоновое притяжение", "Semitone pull"), Loc.t("II ступень на полутон выше тоники (bII) даёт полутоновое притяжение вниз — характерный фригийский оборот.", "The II chord a half step above the tonic (bII) pulls down by a semitone — a characteristic Phrygian turn."), tonic_pc, mode_id, flat)
	if int(iv[1]) == 2 and quality[1] == "major":
		_add_candidate(pool, [1, 0], Loc.t("Мягкое тяготение", "Gentle pull"), Loc.t("Мажорная II ступень на целый тон выше тоники — лидийский оборот: мягкое возвращение вниз.", "A major II chord a whole step above the tonic gives a Lydian turn: a gentle return downward."), tonic_pc, mode_id, flat)
	if int(iv[6]) == 10:
		_add_candidate(pool, [6, 0], Loc.t("Мягкое тяготение", "Gentle pull"), Loc.t("VII ступень на целый тон ниже тоники (bVII) возвращает к I мягко, без острого вводного тона.", "The VII chord a whole step below the tonic (bVII) returns to I smoothly, without a sharp leading tone."), tonic_pc, mode_id, flat)

	# Характерные расширенные обороты.
	if int(iv[4]) == 7 and quality[4] == "major" and int(iv[3]) == 5 and (quality[3] == "major" or quality[3] == "minor"):
		_add_candidate(pool, [3, 4, 0], Loc.t("Сильное тяготение", "Strong pull"), Loc.t("IV готовит движение, мажорная V усиливает тяготение и ведёт к I.", "IV prepares motion, the major V increases the pull and leads to I."), tonic_pc, mode_id, flat)
	if int(iv[4]) == 7 and quality[4] == "major" and int(iv[1]) == 2 and (quality[1] == "major" or quality[1] == "minor"):
		_add_candidate(pool, [1, 4, 0], Loc.t("Сильное тяготение", "Strong pull"), Loc.t("II—V—I: II готовит V, а мажорная V ведёт к тонике.", "ii–V–I: II prepares V, and the major V leads to the tonic."), tonic_pc, mode_id, flat)
	if int(iv[3]) == 5 and quality[3] == "major" and int(iv[6]) == 10 and quality[6] == "major":
		_add_candidate(pool, [3, 6, 0], Loc.t("Мягкое тяготение", "Gentle pull"), Loc.t("Мажорные IV и bVII мягко подводят к I; характерно для миксолидийского и дорийского.", "Major IV and bVII gently lead to I; typical of Mixolydian and Dorian."), tonic_pc, mode_id, flat)
	if int(iv[5]) == 8 and quality[5] == "major" and int(iv[6]) == 10 and quality[6] == "major":
		_add_candidate(pool, [5, 6, 0], Loc.t("Мягкое тяготение", "Gentle pull"), Loc.t("Мажорные bVI и bVII плавно спускаются к минорной тонике; характерно для эолийского.", "Major bVI and bVII step smoothly down to the minor tonic; typical of Aeolian."), tonic_pc, mode_id, flat)

	# Мягкие и условные обороты.
	if int(iv[4]) == 7 and quality[4] == "minor":
		_add_candidate(pool, [4, 0], Loc.t("Мягкое движение", "Gentle motion"), Loc.t("Минорная v не даёт острого вводного тона: возврат к минорной тонике звучит мягко.", "A minor v has no sharp leading tone, so the return to a minor tonic sounds gentle."), tonic_pc, mode_id, flat)
	if int(iv[3]) == 5 and (quality[3] == "major" or quality[3] == "minor"):
		_add_candidate(pool, [3, 0], Loc.t("Мягкое движение", "Gentle motion"), Loc.t("IV → I — плагальный (мягкий) оборот; сильного доминантового напряжения он не создаёт.", "IV → I is a plagal (gentle) cadence; it does not create strong dominant tension."), tonic_pc, mode_id, flat)

	# Страховка для будущих ладов: всегда показываем три диатонических варианта.
	if pool.size() < 3:
		_add_candidate(pool, [3, 0], Loc.t("Условное тяготение", "Conditional pull"), Loc.t("IV → I — простой диатонический оборот; эффект зависит от контекста.", "IV → I is a simple diatonic turn; the effect depends on context."), tonic_pc, mode_id, flat)
	if pool.size() < 3:
		_add_candidate(pool, [6, 0], Loc.t("Условное тяготение", "Conditional pull"), Loc.t("VII → I — диатонический оборот; эффект зависит от контекста.", "VII → I is a diatonic turn; the effect depends on context."), tonic_pc, mode_id, flat)
	if pool.size() < 3:
		_add_candidate(pool, [1, 0], Loc.t("Условное тяготение", "Conditional pull"), Loc.t("II → I — диатонический оборот; эффект зависит от контекста.", "II → I is a diatonic turn; the effect depends on context."), tonic_pc, mode_id, flat)

	var result = []
	for i in range(mini(3, pool.size())):
		result.append(pool[i])
	return result

# --- Анализ фразы ---

static func step_status(melody_pc: int, chord_pcs: Array, scale_pcs: Array) -> Dictionary:
	if melody_pc < 0:
		return {"key": "rest", "label": Loc.t("пауза", "rest"), "detail": Loc.t("Пауза.", "Rest.")}
	var pc = Theory.wrap12(melody_pc)
	if not (pc in scale_pcs):
		return {"key": "outside", "label": Loc.t("вне лада", "outside the mode"), "detail": Loc.t("Ноты нет в текущем ладу: возможен конфликт или красочный акцент.", "The note is not in the current mode: it may create a clash or a colorful accent.")}
	if chord_pcs.is_empty():
		return {"key": "no_chord", "label": Loc.t("нет аккорда", "no chord"), "detail": Loc.t("Аккорд шага не выбран — устойчивость не оценивается.", "No chord is selected for this step, so stability is not evaluated.")}
	if pc in chord_pcs:
		return {"key": "stable", "label": Loc.t("устойчиво", "stable"), "detail": Loc.t("Нота входит в аккорд шага — относительно устойчиво.", "The note is a chord tone of this step, so it sounds relatively stable.")}
	return {"key": "tension", "label": Loc.t("напряжение", "tension"), "detail": Loc.t("Нота лада не входит в аккорд шага — создаёт движение или напряжение.", "The note is in the mode but not in the step chord, so it creates motion or tension.")}

static func analyze_phrase(phrase, tonic_pc: int, mode_id: String) -> Dictionary:
	var scale_notes = Theory.scale_pcs(tonic_pc, mode_id)
	var step_counts = []
	var total = {"stable": 0, "tension": 0, "outside": 0, "no_chord": 0, "rest": 0}
	for i in range(int(phrase.steps.size())):
		var counts = {"stable": 0, "tension": 0, "outside": 0, "no_chord": 0, "rest": 0}
		var chord_pcs = phrase.get_chord_pcs(i, tonic_pc, mode_id)
		var pc = int(phrase.get_melody(i))
		var status = step_status(pc, chord_pcs, scale_notes)
		var key = str(status["key"])
		counts[key] = int(counts[key]) + 1
		total[key] = int(total[key]) + 1
		step_counts.append(counts)
	return {"step_counts": step_counts, "total": total}
