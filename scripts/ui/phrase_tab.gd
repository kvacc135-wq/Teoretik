extends ScrollContainer

const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const Theory = preload("res://scripts/music/theory.gd")
const Recommendations = preload("res://scripts/music/recommendations.gd")
const HelpLink = preload("res://scripts/ui/help_link.gd")
const GlossaryText = preload("res://scripts/ui/glossary_text.gd")
const Loc = preload("res://scripts/i18n/loc.gd")

var state = null
var audio = null

func _make_body(markup: String, base_size: int = 14, base_color: Color = Color(0.910, 0.925, 0.953)) -> GlossaryText:
	var body = GlossaryText.new()
	body.setup(markup, base_size, base_color, Callable(state, "request_help"))
	return body

var _info_label: Label = null
var _message_label: Label = null
var _add_btn: Button = null
var _play_btn: Button = null
var _stop_btn: Button = null
var _loop_toggle: CheckBox = null
var _uniform_toggle: CheckBox = null
var _clear_btn: Button = null
var _steps_flow: HFlowContainer = null
var _summary_label: Label = null
var _step_cards: Array = []
var _next_card_id: int = 1
var _updating: bool = false
var _phrase_playing: bool = false

func _ready() -> void:
	horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	size_flags_horizontal = Control.SIZE_EXPAND_FILL
	size_flags_vertical = Control.SIZE_EXPAND_FILL
	_build()
	refresh()

func _build() -> void:
	var content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 10)
	add_child(content)

	content.add_child(HelpLink.make_link_button(Loc.t("Редактор фразы", "Phrase Editor"), 22, UiTheme.TEXT, "phrase_melody", state, Loc.t("Справка: мелодия, мотив и фраза", "Help: melody, motif and phrase")))
	content.add_child(_make_body(Loc.t("Соберите последовательность шагов: в каждом шаге можно выбрать один [[chord_basics|аккорд]] и одну ноту [[phrase_melody|мелодии]]. Шагов может быть сколько угодно — добавляйте их кнопкой «+ Добавить шаг». Темп и такты не задаются: шаги сменяются каждые 2.5 с. По умолчанию включено «Повторять»: последовательность идёт по кругу, и каждый шаг, включая последний, длится 2.5 с и плавно затухает. Если снять галочку, фраза проиграется один раз, а последний шаг дозвучит сэмпл до конца. Галочка «Аккорды в одной октаве» автоматически подбирает [[inversions|обращения]], чтобы все аккорды укладывались в одну октаву C–B и не прыгали вверх; под каждым аккордом видно, какие ноты звучат и какая это форма. [[voicings_register|Подробнее о регистре и обращениях]] · [[mode_scale_key|лад и тоника]] · [[guitar_tab|табулатура]]. Октавы аккордов и мелодии выбираются переключателями в шапке.", "Build a sequence of steps: in each step you can choose one [[chord_basics|chord]] and one [[phrase_melody|melody]] note. You can add as many steps as you like with the “+ Add step” button. Tempo and bars are not set: steps change every 2.5 s. “Loop” is on by default: the sequence repeats and each step, including the last, lasts 2.5 s and fades out smoothly. If you clear the checkbox, the phrase plays once and the last step lets its sample ring out. The “Chords in one octave” checkbox automatically picks [[inversions|inversions]] so all chords fit within one C–B octave instead of jumping upward; under each chord you can see which notes sound and which form it is. [[voicings_register|More about register and inversions]] · [[mode_scale_key|mode and tonic]] · [[guitar_tab|tablature]]. Chord and melody octaves are chosen with the selectors in the header."), 15, UiTheme.MUTED))
	_info_label = UiTheme.make_label("", 15, UiTheme.ACCENT)
	content.add_child(_info_label)

	var toolbar = HBoxContainer.new()
	toolbar.add_theme_constant_override("separation", 8)
	content.add_child(toolbar)

	_add_btn = Button.new()
	_add_btn.text = Loc.t("+ Добавить шаг", "+ Add step")
	_add_btn.tooltip_text = Loc.t("Добавить в конец последовательности ещё один шаг с пустыми аккордом и нотой.", "Add another step with an empty chord and melody note to the end of the sequence.")
	_add_btn.pressed.connect(_on_add_pressed)
	toolbar.add_child(_add_btn)

	_play_btn = Button.new()
	_play_btn.text = Loc.t("▶ Прослушать", "▶ Play")
	_play_btn.tooltip_text = Loc.t("Проиграть последовательность шагов: аккорд и нота каждого шага звучат вместе, шаги сменяются каждые 2.5 секунды. С галочкой «Повторять» фраза идёт по кругу, и последний шаг тоже затухает через 2.5 с; без галочки фраза звучит один раз, а последний шаг дозвучивает сэмпл до конца. Октавы и способ раскладки аккордов берутся из переключателей и галочки над карточками.", "Play the sequence of steps: each step's chord and melody note sound together, and steps change every 2.5 seconds. With “Loop” checked, the phrase repeats and the last step also fades out after 2.5 s; without it, the phrase plays once and the last step lets its sample ring out. Octaves and the chord layout method come from the header selectors and the checkbox above the cards.")
	_play_btn.pressed.connect(_on_play_pressed)
	if audio == null:
		_play_btn.disabled = true
	toolbar.add_child(_play_btn)

	_stop_btn = Button.new()
	_stop_btn.text = Loc.t("■ Стоп", "■ Stop")
	_stop_btn.tooltip_text = Loc.t("Остановить воспроизведение, включая финальный хвост последнего шага.", "Stop playback, including the final tail of the last step.")
	_stop_btn.pressed.connect(_on_stop_pressed)
	if audio == null:
		_stop_btn.disabled = true
	toolbar.add_child(_stop_btn)

	_loop_toggle = CheckBox.new()
	_loop_toggle.text = Loc.t("Повторять", "Loop")
	_loop_toggle.button_pressed = true
	_loop_toggle.tooltip_text = Loc.t("Включено: фраза повторяется по кругу, последний шаг звучит 2.5 с и затухает, как остальные. Выключено: фраза проигрывается один раз, последний шаг дозвучивает сэмпл до конца.", "On: the phrase repeats and the last step lasts 2.5 s and fades out like the others. Off: the phrase plays once and the last step lets its sample ring out.")
	_loop_toggle.toggled.connect(_on_loop_toggled)
	toolbar.add_child(_loop_toggle)

	_uniform_toggle = CheckBox.new()
	_uniform_toggle.text = Loc.t("Аккорды в одной октаве", "Chords in one octave")
	_uniform_toggle.button_pressed = true
	_uniform_toggle.tooltip_text = Loc.t("Включено: для каждого аккорда автоматически выбирается обращение, при котором все ноты лежат в пределах C–B выбранной октавы (аккорды не прыгают вверх из-за высоких корней). Выключено: аккорд строится от корня вверх (основной вид).", "On: each chord automatically gets the inversion that keeps all its notes within C–B of the selected octave (so chords do not jump up because of high roots). Off: each chord is built upward from the root (root position).")
	_uniform_toggle.toggled.connect(_on_uniform_toggled)
	toolbar.add_child(_uniform_toggle)

	_clear_btn = Button.new()
	_clear_btn.text = Loc.t("Очистить", "Clear")
	_clear_btn.tooltip_text = Loc.t("Убрать все аккорды и ноты и вернуть четыре пустых шага.", "Remove all chords and notes and restore four empty steps.")
	_clear_btn.pressed.connect(_on_clear_pressed)
	toolbar.add_child(_clear_btn)

	_message_label = UiTheme.make_label("", 14, UiTheme.MUTED)
	content.add_child(_message_label)

	content.add_child(_make_body(Loc.t("Обозначения и цвет текста в ячейках: ● / жёлтый — нота [[chord_basics|аккорда]]; ○ / синий — другая нота [[mode_scale_key|лада]]; ! / красный — нота вне лада; — / серый — пауза или аккорд не выбран. Статус относится к аккорду этого же шага и является приблизительной подсказкой. Подробнее: [[harmonic_functions|устойчивость и напряжение]] · [[phrase_melody|мелодия и фраза]].", "Symbols and text colors in the cells: ● / gold — a [[chord_basics|chord]] tone; ○ / blue — another note of the [[mode_scale_key|mode]]; ! / red — a note outside the mode; — / gray — a rest or no chord selected. The status refers to the chord of the same step and is an approximate hint. More: [[harmonic_functions|stability and tension]] · [[phrase_melody|melody and phrase]]."), 14, UiTheme.TEXT))

	var steps_panel = UiTheme.make_panel(UiTheme.PANEL, 12, 10, 8)
	steps_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(steps_panel)

	_steps_flow = HFlowContainer.new()
	_steps_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_steps_flow.add_theme_constant_override("h_separation", 10)
	_steps_flow.add_theme_constant_override("v_separation", 10)
	steps_panel.add_child(_steps_flow)

	_summary_label = UiTheme.make_label("", 14, UiTheme.TEXT)
	content.add_child(_summary_label)
	content.add_child(_make_body(Loc.t("Статусы — приблизительная теоретическая подсказка: учитывается только совпадение нот с аккордом шага, а не ритм, мелодическая линия и контекст. При смене лада или тоники аккорды пересчитываются по ступеням, а ноты мелодии сохраняются; если нота выпадает из нового лада, появляется отметка «!». Подробнее: [[voicings_register|регистр и обращения]] · [[guitar_tab|табулатура]].", "Statuses are approximate theory hints: only the match between the melody note and the step's chord is considered, not rhythm, melodic line or context. When the mode or tonic changes, chords are recalculated by degree while melody notes are kept; if a note falls outside the new mode, it gets a “!” marker. More: [[voicings_register|register and inversions]] · [[guitar_tab|tablature]]."), 13, UiTheme.MUTED))

	if audio != null:
		audio.playback_finished.connect(_on_audio_finished)

func _make_option_button(tooltip: String) -> OptionButton:
	var btn = OptionButton.new()
	btn.fit_to_longest_item = false
	btn.clip_text = true
	btn.custom_minimum_size = Vector2(200, 36)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiTheme.set_base_font_size(btn, 14)
	btn.tooltip_text = tooltip
	return btn

func _create_step_card(step_index: int) -> Dictionary:
	var card = {"id": _next_card_id}
	_next_card_id += 1

	var panel = UiTheme.make_panel(UiTheme.PANEL_ALT, 10, 10, 8)
	panel.custom_minimum_size = Vector2(240, 0)
	panel.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	card["panel"] = panel

	var box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 5)
	panel.add_child(box)

	var header = HBoxContainer.new()
	header.add_theme_constant_override("separation", 6)
	box.add_child(header)
	var title = UiTheme.make_label(Loc.t("Шаг {n}", "Step {n}", {"n": step_index + 1}), 16, UiTheme.TEXT, false)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	card["title"] = title
	var delete_btn = Button.new()
	delete_btn.text = "×"
	delete_btn.tooltip_text = Loc.t("Удалить шаг (должен остаться хотя бы один шаг)", "Delete this step (at least one step must remain)")
	delete_btn.custom_minimum_size = Vector2(30, 28)
	header.add_child(delete_btn)
	card["delete_btn"] = delete_btn

	box.add_child(UiTheme.make_label(Loc.t("Аккорд", "Chord"), 13, UiTheme.CHORD, false))
	var chord_btn = _make_option_button(Loc.t("Аккорд шага: выберите ступень лада или «нет аккорда»", "Step chord: choose a mode degree or “no chord”"))
	box.add_child(chord_btn)
	card["chord_btn"] = chord_btn

	var voicing_label = UiTheme.make_label("", 12, UiTheme.MUTED)
	HelpLink.bind_label_help(voicing_label, state)
	box.add_child(voicing_label)
	card["voicing_label"] = voicing_label

	box.add_child(UiTheme.make_label(Loc.t("Нота мелодии", "Melody note"), 13, UiTheme.SCALE, false))
	var melody_btn = _make_option_button(Loc.t("Нота мелодии: ● входит в аккорд, ○ другая нота лада, ! вне лада", "Melody note: ● chord tone, ○ other note of the mode, ! outside the mode"))
	box.add_child(melody_btn)
	card["melody_btn"] = melody_btn

	delete_btn.pressed.connect(_on_delete_pressed.bind(card))
	chord_btn.item_selected.connect(_on_chord_selected.bind(card))
	melody_btn.item_selected.connect(_on_melody_selected.bind(card))
	return card

func _add_card(step_index: int, tonic: int, mode_id: String, flat: bool) -> Dictionary:
	var card = _create_step_card(step_index)
	_step_cards.append(card)
	_steps_flow.add_child(card["panel"])
	_fill_chord_options(card, step_index, tonic, mode_id, flat)
	_update_voicing_label(card, step_index, tonic, mode_id, flat)
	_fill_melody_options(card, step_index, tonic, mode_id, flat)
	return card

func _card_index(card: Dictionary) -> int:
	var card_id = int(card.get("id", -1))
	for i in range(_step_cards.size()):
		if int(_step_cards[i].get("id", -2)) == card_id:
			return i
	return -1

func _renumber_cards() -> void:
	var single_step = _step_cards.size() <= 1
	for i in range(_step_cards.size()):
		var card = _step_cards[i]
		card["title"].text = Loc.t("Шаг {n}", "Step {n}", {"n": i + 1})
		card["delete_btn"].disabled = single_step

func _rebuild_cards(tonic: int, mode_id: String, flat: bool) -> void:
	for card in _step_cards:
		var panel = card["panel"]
		_steps_flow.remove_child(panel)
		panel.queue_free()
	_step_cards = []
	for i in range(state.phrase.steps.size()):
		_add_card(i, tonic, mode_id, flat)
	_renumber_cards()

func _select_meta(btn: OptionButton, value: int) -> void:
	for i in range(btn.item_count):
		if int(btn.get_item_metadata(i)) == value:
			btn.select(i)
			return
	if btn.item_count > 0:
		btn.select(0)

func refresh() -> void:
	if _steps_flow == null or state == null:
		return
	_updating = true
	if _phrase_playing:
		if audio != null:
			audio.stop()
		_message_label.text = Loc.t("Остановлено.", "Stopped.")
		_message_label.add_theme_color_override("font_color", UiTheme.MUTED)
	_phrase_playing = false
	var flat = bool(state.flat_display)
	var tonic = int(state.root_pc)
	var mode_id = str(state.mode_id)

	_info_label.text = Loc.t("Активный лад: {mode}. Выберите лад во вкладке «Гаммы и лады».", "Active mode: {mode}. You can choose another mode on the Scales & Modes tab.", {"mode": Theory.mode_label(tonic, mode_id, flat)})
	var fit = state.fit_for_mode(mode_id)
	if not fit.is_empty() and not bool(fit["full"]):
		_info_label.text += Loc.t(" Аккорд с первой вкладки входит в этот лад не полностью — на редактор это не влияет: аккорды шагов строятся по ступеням выбранного лада.", " The chord from the first tab is not fully contained in this mode — this does not affect the editor: step chords are built from the degrees of the selected mode.")

	_rebuild_cards(tonic, mode_id, flat)
	_update_summary()
	_updating = false

func _fill_chord_options(card: Dictionary, step_index: int, tonic: int, mode_id: String, flat: bool) -> void:
	var btn: OptionButton = card["chord_btn"]
	btn.set_block_signals(true)
	btn.clear()
	btn.add_item(Loc.t("— нет аккорда", "— no chord"))
	btn.set_item_metadata(0, -1)
	for deg in range(7):
		var triad = Theory.degree_triad(tonic, mode_id, deg)
		var chord_label = Theory.chord_symbol_from_type(int(triad["root_pc"]), triad["type"], flat)
		btn.add_item("%s — %s" % [Theory.degree_roman(deg), chord_label])
		btn.set_item_metadata(btn.item_count - 1, deg)
	var selected_degree = state.phrase.get_chord_degree(step_index)
	_select_meta(btn, selected_degree)
	var chord_color = UiTheme.MUTED
	if selected_degree >= 0:
		chord_color = UiTheme.CHORD_FG
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		btn.add_theme_color_override(color_name, chord_color)
	btn.set_block_signals(false)

func _update_voicing_label(card: Dictionary, step_index: int, tonic: int, mode_id: String, flat: bool) -> void:
	var label: Label = card["voicing_label"]
	var degree = state.phrase.get_chord_degree(step_index)
	if degree < 0:
		label.text = Loc.t("Аккорд не выбран", "No chord selected")
		HelpLink.set_label_help(label, "", UiTheme.MUTED)
		return
	var uniform = _uniform_toggle.button_pressed
	var midis = state.phrase.chord_midis(tonic, mode_id, degree, int(state.chord_octave), uniform)
	var inv = 0
	if uniform:
		var triad = Theory.degree_triad(tonic, mode_id, degree)
		inv = Theory.voicing_inversion(triad["pcs"], midis)
	label.text = Loc.t("Звучит: {notes} · {inversion}", "Sounds: {notes} · {inversion}", {"notes": _midi_names(midis, flat), "inversion": Theory.inversion_name(inv)})
	HelpLink.set_label_help(label, "inversions", UiTheme.CHORD_FG)

func _midi_names(midis: Array, flat: bool) -> String:
	var names = []
	for midi in midis:
		names.append(Theory.midi_note_label(int(midi), flat))
	return ", ".join(names)

func _fill_melody_options(card: Dictionary, step_index: int, tonic: int, mode_id: String, flat: bool) -> void:
	var btn: OptionButton = card["melody_btn"]
	var scale_notes = Theory.scale_pcs(tonic, mode_id)
	var chord_pcs = state.phrase.get_chord_pcs(step_index, tonic, mode_id)
	btn.set_block_signals(true)
	btn.clear()
	btn.add_item(Loc.t("— пауза", "— rest"))
	btn.set_item_metadata(0, -1)
	for pc in scale_notes:
		var pc_int = int(pc)
		var status = Recommendations.step_status(pc_int, chord_pcs, scale_notes)
		var key = str(status["key"])
		var marker = "●"
		if key == "tension" or key == "no_chord":
			marker = "○"
		elif key == "outside":
			marker = "!"
		var status_text = str(status["label"])
		if key == "no_chord":
			status_text = Loc.t("без оценки", "not rated")
		btn.add_item("%s %s — %s" % [marker, Theory.note_label(pc_int, flat), status_text])
		btn.set_item_metadata(btn.item_count - 1, pc_int)
	var current = state.phrase.get_melody(step_index)
	if current >= 0 and not (current in scale_notes):
		btn.add_item(Loc.t("! {note} — вне лада", "! {note} — outside the mode", {"note": Theory.note_label(current, flat)}))
		btn.set_item_metadata(btn.item_count - 1, current)
	_select_meta(btn, current)
	_style_melody_button(btn, current, chord_pcs, scale_notes)
	btn.set_block_signals(false)

func _style_melody_button(btn: OptionButton, current: int, chord_pcs: Array, scale_notes: Array) -> void:
	var text_color = UiTheme.MUTED
	var detail = Loc.t("пауза.", "rest.")
	if current >= 0:
		var current_status = Recommendations.step_status(current, chord_pcs, scale_notes)
		var current_key = str(current_status["key"])
		detail = str(current_status["detail"])
		if current_key == "stable":
			text_color = UiTheme.CHORD_FG
		elif current_key == "outside":
			text_color = UiTheme.DANGER_FG
		else:
			text_color = UiTheme.SCALE_FG
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		btn.add_theme_color_override(color_name, text_color)
	btn.tooltip_text = Loc.t("Нота мелодии: ● входит в аккорд, ○ другая нота лада, ! вне лада. Сейчас: ", "Melody note: ● chord tone, ○ other note of the mode, ! outside the mode. Current: ") + detail

func _update_summary() -> void:
	var analysis = Recommendations.analyze_phrase(state.phrase, int(state.root_pc), str(state.mode_id))
	var step_counts = analysis["step_counts"]
	var group_keys = ["stable", "tension", "outside", "no_chord"]
	var groups = {"stable": [], "tension": [], "outside": [], "no_chord": []}
	for i in range(step_counts.size()):
		var counts = step_counts[i]
		for key in group_keys:
			if int(counts[key]) > 0:
				groups[key].append(str(i + 1))
				break
	var parts = []
	if groups["stable"].size() > 0:
		parts.append(Loc.t("Устойчиво: шаги {steps}", "Stable: steps {steps}", {"steps": ", ".join(groups["stable"])}))
	if groups["tension"].size() > 0:
		parts.append(Loc.t("Напряжение: шаги {steps}", "Tension: steps {steps}", {"steps": ", ".join(groups["tension"])}))
	if groups["outside"].size() > 0:
		parts.append(Loc.t("Вне лада: шаги {steps}", "Outside the mode: steps {steps}", {"steps": ", ".join(groups["outside"])}))
	if groups["no_chord"].size() > 0:
		parts.append(Loc.t("Без аккорда: шаги {steps}", "No chord: steps {steps}", {"steps": ", ".join(groups["no_chord"])}))
	var header = Loc.t("Приблизительная сводка (только совпадение нот с аккордом шага, не оценка музыкальности):", "Approximate summary (only the match of notes with the step's chord, not a judgment of musicality):")
	if parts.is_empty():
		if state.phrase.has_content():
			_summary_label.text = header + "\n" + Loc.t("Добавьте ноты мелодии, чтобы увидеть устойчивость и напряжение.", "Add melody notes to see stability and tension.")
		else:
			_summary_label.text = header + "\n" + Loc.t("Фраза пока пуста: добавьте аккорды и ноты.", "The phrase is still empty: add chords and notes.")
	else:
		_summary_label.text = header + "\n" + ". ".join(parts) + "."

func _on_chord_selected(index: int, card: Dictionary) -> void:
	if _updating:
		return
	var step_index = _card_index(card)
	if step_index < 0:
		return
	var degree = int(card["chord_btn"].get_item_metadata(index))
	state.phrase.set_chord(step_index, degree)
	var tonic = int(state.root_pc)
	var mode_id = str(state.mode_id)
	var flat = bool(state.flat_display)
	_update_voicing_label(card, step_index, tonic, mode_id, flat)
	_fill_melody_options(card, step_index, tonic, mode_id, flat)
	_update_summary()

func _on_melody_selected(index: int, card: Dictionary) -> void:
	if _updating:
		return
	var step_index = _card_index(card)
	if step_index < 0:
		return
	var pc = int(card["melody_btn"].get_item_metadata(index))
	state.phrase.set_melody(step_index, pc)
	var tonic = int(state.root_pc)
	var mode_id = str(state.mode_id)
	var scale_notes = Theory.scale_pcs(tonic, mode_id)
	var chord_pcs = state.phrase.get_chord_pcs(step_index, tonic, mode_id)
	_style_melody_button(card["melody_btn"], state.phrase.get_melody(step_index), chord_pcs, scale_notes)
	_update_summary()

func _on_add_pressed() -> void:
	if _updating:
		return
	if _phrase_playing:
		if audio != null:
			audio.stop()
		_phrase_playing = false
		_message_label.text = Loc.t("Остановлено.", "Stopped.")
		_message_label.add_theme_color_override("font_color", UiTheme.MUTED)
	var new_index = state.phrase.add_step()
	_updating = true
	var card = _add_card(new_index, int(state.root_pc), str(state.mode_id), bool(state.flat_display))
	_renumber_cards()
	_update_summary()
	_updating = false
	call_deferred("_scroll_to_card", card["panel"])

func _scroll_to_card(panel: Control) -> void:
	if panel != null and is_instance_valid(panel):
		ensure_control_visible(panel)

func _on_delete_pressed(card: Dictionary) -> void:
	if _updating:
		return
	var step_index = _card_index(card)
	if step_index < 0 or _step_cards.size() <= 1:
		return
	if _phrase_playing:
		if audio != null:
			audio.stop()
		_phrase_playing = false
		_message_label.text = Loc.t("Остановлено.", "Stopped.")
		_message_label.add_theme_color_override("font_color", UiTheme.MUTED)
	state.phrase.remove_step(step_index)
	_updating = true
	_step_cards.remove_at(step_index)
	var panel = card["panel"]
	_steps_flow.remove_child(panel)
	panel.queue_free()
	_renumber_cards()
	_update_summary()
	_updating = false

func _on_play_pressed() -> void:
	if audio == null:
		return
	if not state.phrase.has_content():
		_phrase_playing = false
		_message_label.text = Loc.t("Фраза пуста: добавьте аккорд или ноту.", "The phrase is empty: add a chord or a note.")
		_message_label.add_theme_color_override("font_color", UiTheme.TENSION)
		return
	var loop_enabled = _loop_toggle.button_pressed
	var uniform = _uniform_toggle.button_pressed
	var steps = state.phrase.to_steps(int(state.root_pc), str(state.mode_id), int(state.chord_octave), int(state.melody_octave), uniform)
	var source = str(state.sound_source)
	var source_note = Loc.t("басс-секвенсор, 435 Гц", "bass sequencer, 435 Hz")
	if source == "guitar":
		source_note = Loc.t("гитара, 440 Гц", "guitar, 440 Hz")
	audio.play_steps(steps, loop_enabled, source, int(state.chord_delay_ms))
	_phrase_playing = true
	var ending = Loc.t("фраза повторяется по кругу до нажатия «Стоп».", "the phrase repeats until “Stop” is pressed.")
	if not loop_enabled:
		ending = Loc.t("последний шаг звучит до конца сэмпла.", "the last step rings out to the end of its sample.")
	var voicing_note = Loc.t("аккорды — в одной октаве", "chords in one octave")
	if not uniform:
		voicing_note = Loc.t("аккорды — основной вид", "chords in root position")
	_message_label.text = Loc.t("Звучит последовательность: шагов {steps} (звук — {source}; аккорды — октава {chord_oct}, {voicing}; мелодия — октава {melody_oct}). Шаги сменяются каждые 2.5 с; {ending}", "Playing the sequence: {steps} steps (sound — {source}; chords — octave {chord_oct}, {voicing}; melody — octave {melody_oct}). Steps change every 2.5 s; {ending}", {"steps": steps.size(), "source": source_note, "chord_oct": int(state.chord_octave), "voicing": voicing_note, "melody_oct": int(state.melody_octave), "ending": ending})
	_message_label.add_theme_color_override("font_color", UiTheme.MUTED)

func _on_loop_toggled(enabled: bool) -> void:
	if audio != null:
		audio.set_loop(enabled)

func _on_uniform_toggled(_enabled: bool) -> void:
	if _updating:
		return
	if _phrase_playing:
		if audio != null:
			audio.stop()
		_phrase_playing = false
		_message_label.text = Loc.t("Остановлено.", "Stopped.")
		_message_label.add_theme_color_override("font_color", UiTheme.MUTED)
	_updating = true
	var tonic = int(state.root_pc)
	var mode_id = str(state.mode_id)
	var flat = bool(state.flat_display)
	for i in range(_step_cards.size()):
		_update_voicing_label(_step_cards[i], i, tonic, mode_id, flat)
	_updating = false

func _on_stop_pressed() -> void:
	if audio != null:
		audio.stop()
	_phrase_playing = false
	_message_label.text = Loc.t("Остановлено.", "Stopped.")
	_message_label.add_theme_color_override("font_color", UiTheme.MUTED)

func _on_clear_pressed() -> void:
	if _updating:
		return
	if audio != null:
		audio.stop()
	_phrase_playing = false
	state.phrase.clear()
	_message_label.text = Loc.t("Фраза очищена.", "Phrase cleared.")
	_message_label.add_theme_color_override("font_color", UiTheme.MUTED)
	refresh()

func _on_audio_finished() -> void:
	if not _phrase_playing:
		return
	_phrase_playing = false
	_message_label.text = Loc.t("Прослушивание завершено.", "Playback finished.")
	_message_label.add_theme_color_override("font_color", UiTheme.MUTED)
