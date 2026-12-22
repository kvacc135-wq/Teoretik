extends ScrollContainer

const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const Theory = preload("res://scripts/music/theory.gd")
const Recommendations = preload("res://scripts/music/recommendations.gd")

const BARS := 4
const BEATS := 4

var state = null
var audio = null

var _info_label: Label = null
var _message_label: Label = null
var _tempo_spin: SpinBox = null
var _play_btn: Button = null
var _stop_btn: Button = null
var _clear_btn: Button = null
var _grid: GridContainer = null
var _chord_options: Array = []
var _melody_options: Array = []
var _summary_label: Label = null
var _updating = false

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

	content.add_child(UiTheme.make_label("Редактор фразы", 22, UiTheme.TEXT, false))
	content.add_child(UiTheme.make_label("Соберите последовательность из 4 тактов: выберите аккорд для каждого такта и добавьте ноты мелодии по долям. Аккорд такта звучит целый такт, нота — одну долю. Аккорды выбираются по ступеням активного лада; при смене лада или тоники они пересчитываются.", 15, UiTheme.MUTED))
	_info_label = UiTheme.make_label("", 15, UiTheme.ACCENT)
	content.add_child(_info_label)

	var toolbar = HBoxContainer.new()
	toolbar.add_theme_constant_override("separation", 8)
	content.add_child(toolbar)
	var tempo_label = UiTheme.make_label("Темп:", 14, UiTheme.MUTED, false)
	toolbar.add_child(tempo_label)
	_tempo_spin = SpinBox.new()
	_tempo_spin.min_value = 50
	_tempo_spin.max_value = 160
	_tempo_spin.step = 1
	_tempo_spin.value = float(state.bpm)
	_tempo_spin.suffix = " BPM"
	_tempo_spin.custom_minimum_size = Vector2(110, 0)
	_tempo_spin.tooltip_text = "Скорость воспроизведения фразы: от 50 до 160 ударов в минуту. На расчёт нот темп не влияет."
	_tempo_spin.value_changed.connect(_on_tempo_changed)
	toolbar.add_child(_tempo_spin)

	_play_btn = Button.new()
	_play_btn.text = "▶ Прослушать"
	_play_btn.tooltip_text = "Синтезировать и прослушать всю фразу с выбранным темпом."
	_play_btn.pressed.connect(_on_play_pressed)
	if audio == null:
		_play_btn.disabled = true
	toolbar.add_child(_play_btn)

	_stop_btn = Button.new()
	_stop_btn.text = "■ Стоп"
	_stop_btn.tooltip_text = "Остановить воспроизведение."
	_stop_btn.pressed.connect(_on_stop_pressed)
	if audio == null:
		_stop_btn.disabled = true
	toolbar.add_child(_stop_btn)

	_clear_btn = Button.new()
	_clear_btn.text = "Очистить фразу"
	_clear_btn.tooltip_text = "Убрать все аккорды и ноты из редактора."
	_clear_btn.pressed.connect(_on_clear_pressed)
	toolbar.add_child(_clear_btn)

	_message_label = UiTheme.make_label("", 14, UiTheme.MUTED)
	content.add_child(_message_label)

	content.add_child(UiTheme.make_label("Обозначения и цвет текста в ячейках: ● / жёлтый — нота аккорда; ○ / синий — другая нота лада; ! / красный — нота вне лада; — / серый — пауза или аккорд не выбран. Статусы подсказывают, где звучание относительно устойчиво, а где создаёт напряжение.", 14, UiTheme.TEXT))

	var grid_panel = UiTheme.make_panel(UiTheme.PANEL, 12, 10, 8)
	grid_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(grid_panel)

	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 6)
	grid_panel.add_child(_grid)

	var corner = UiTheme.make_label("", 14, UiTheme.MUTED, false)
	corner.custom_minimum_size = Vector2(64, 0)
	_grid.add_child(corner)
	for bar in range(BARS):
		var head = UiTheme.make_label("Такт %d" % (bar + 1), 16, UiTheme.TEXT, false)
		head.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_grid.add_child(head)

	var chord_row_label = UiTheme.make_label("Аккорд", 14, UiTheme.CHORD, false)
	chord_row_label.custom_minimum_size = Vector2(64, 0)
	_grid.add_child(chord_row_label)
	for bar in range(BARS):
		var chord_btn = _make_option_button("Аккорд такта: выберите ступень лада или «нет аккорда»")
		chord_btn.item_selected.connect(_on_chord_selected.bind(bar))
		_grid.add_child(chord_btn)
		_chord_options.append(chord_btn)

	for i in range(BARS * BEATS):
		_melody_options.append(null)
	for beat in range(BEATS):
		var beat_label = UiTheme.make_label("Доля %d" % (beat + 1), 14, UiTheme.SCALE, false)
		beat_label.custom_minimum_size = Vector2(64, 0)
		_grid.add_child(beat_label)
		for bar in range(BARS):
			var melody_btn = _make_option_button("Нота на долю: ● входит в аккорд, ○ другая нота лада, ! вне лада")
			melody_btn.item_selected.connect(_on_melody_selected.bind(bar, beat))
			_grid.add_child(melody_btn)
			_melody_options[bar * BEATS + beat] = melody_btn

	_summary_label = UiTheme.make_label("", 14, UiTheme.TEXT)
	content.add_child(_summary_label)
	content.add_child(UiTheme.make_label("Статусы — приблизительная теоретическая подсказка: учитывается только совпадение нот с аккордом такта, но не ритм, мелодическая линия и контекст. При смене лада или тоники аккорды пересчитываются по ступеням, а ноты мелодии сохраняются; если нота выпадает из нового лада, появляется отметка «!».", 13, UiTheme.MUTED))

func _make_option_button(tooltip: String) -> OptionButton:
	var btn = OptionButton.new()
	btn.fit_to_longest_item = false
	btn.clip_text = true
	btn.custom_minimum_size = Vector2(198, 36)
	btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn.add_theme_font_size_override("font_size", 14)
	btn.tooltip_text = tooltip
	return btn

func _select_meta(btn: OptionButton, value: int) -> void:
	for i in range(btn.item_count):
		if int(btn.get_item_metadata(i)) == value:
			btn.select(i)
			return
	if btn.item_count > 0:
		btn.select(0)

func refresh() -> void:
	if _grid == null or state == null:
		return
	_updating = true
	var flat = bool(state.flat_display)
	var tonic = int(state.root_pc)
	var mode_id = str(state.mode_id)

	_info_label.text = "Активный лад: %s. Выберите лад во вкладке «Гаммы и лады»." % Theory.mode_label(tonic, mode_id, flat)
	var fit = state.fit_for_mode(mode_id)
	if not fit.is_empty() and not bool(fit["full"]):
		_info_label.text += " Аккорд с первой вкладки входит в этот лад не полностью — на редактор это не влияет: аккорды фразы строятся по ступеням выбранного лада."

	_tempo_spin.set_block_signals(true)
	_tempo_spin.value = float(state.bpm)
	_tempo_spin.set_block_signals(false)

	for bar in range(BARS):
		_fill_chord_options(bar, tonic, mode_id, flat)
		_rebuild_melody_options(bar, tonic, mode_id, flat)
	_update_summary()
	_updating = false

func _fill_chord_options(bar: int, tonic: int, mode_id: String, flat: bool) -> void:
	var btn = _chord_options[bar]
	btn.set_block_signals(true)
	btn.clear()
	btn.add_item("— нет аккорда")
	btn.set_item_metadata(0, -1)
	for deg in range(7):
		var triad = Theory.degree_triad(tonic, mode_id, deg)
		var chord_label = Theory.chord_symbol_from_type(int(triad["root_pc"]), triad["type"], flat)
		btn.add_item("%s — %s" % [Theory.degree_roman(deg), chord_label])
		btn.set_item_metadata(btn.item_count - 1, deg)
	var selected_degree = int(state.phrase.get_chord_degree(bar))
	_select_meta(btn, selected_degree)
	var chord_color = UiTheme.MUTED
	if selected_degree >= 0:
		chord_color = UiTheme.CHORD_FG
	for color_name in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		btn.add_theme_color_override(color_name, chord_color)
	btn.set_block_signals(false)

func _rebuild_melody_options(bar: int, tonic: int, mode_id: String, flat: bool) -> void:
	var scale_notes = Theory.scale_pcs(tonic, mode_id)
	var chord_pcs = state.phrase.get_chord_pcs(bar, tonic, mode_id)
	for beat in range(BEATS):
		var btn = _melody_options[bar * BEATS + beat]
		btn.set_block_signals(true)
		btn.clear()
		btn.add_item("— пауза")
		btn.set_item_metadata(0, -1)
		for pc in scale_notes:
			var pc_int = int(pc)
			var status = Recommendations.beat_status(pc_int, chord_pcs, scale_notes)
			var key = str(status["key"])
			var marker = "●"
			if key == "tension" or key == "no_chord":
				marker = "○"
			elif key == "outside":
				marker = "!"
			var status_text = str(status["label"])
			if key == "no_chord":
				status_text = "без оценки"
			btn.add_item("%s %s — %s" % [marker, Theory.note_label(pc_int, flat), status_text])
			btn.set_item_metadata(btn.item_count - 1, pc_int)
		var current = int(state.phrase.get_melody(bar, beat))
		if current >= 0 and not (current in scale_notes):
			btn.add_item("! %s — вне лада" % Theory.note_label(current, flat))
			btn.set_item_metadata(btn.item_count - 1, current)
		_select_meta(btn, current)
		var text_color = UiTheme.MUTED
		var detail = "пауза."
		if current >= 0:
			var current_status = Recommendations.beat_status(current, chord_pcs, scale_notes)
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
		btn.tooltip_text = "Нота на долю: ● входит в аккорд, ○ другая нота лада, ! вне лада. Сейчас: " + detail
		btn.set_block_signals(false)

func _update_summary() -> void:
	var analysis = Recommendations.analyze_phrase(state.phrase, int(state.root_pc), str(state.mode_id))
	var lines = ["Приблизительная сводка по тактам (только совпадение нот с аккордом, не оценка музыкальности):"]
	for bar in range(BARS):
		var counts = analysis["bar_counts"][bar]
		var parts = []
		if int(counts["stable"]) > 0:
			parts.append("устойчиво: %d" % int(counts["stable"]))
		if int(counts["tension"]) > 0:
			parts.append("напряжение: %d" % int(counts["tension"]))
		if int(counts["outside"]) > 0:
			parts.append("вне лада: %d" % int(counts["outside"]))
		if int(counts["no_chord"]) > 0:
			parts.append("нет аккорда: %d" % int(counts["no_chord"]))
		if int(counts["rest"]) == BEATS:
			parts.append("пусто")
		elif parts.is_empty():
			parts.append("только паузы")
		lines.append("Такт %d: %s." % [bar + 1, ", ".join(parts)])
	_summary_label.text = "\n".join(lines)

func _on_chord_selected(index: int, bar: int) -> void:
	if _updating:
		return
	var degree = int(_chord_options[bar].get_item_metadata(index))
	state.phrase.set_chord(bar, degree)
	call_deferred("_refresh_bar_after_edit", bar)

func _on_melody_selected(index: int, bar: int, beat: int) -> void:
	if _updating:
		return
	var pc = int(_melody_options[bar * BEATS + beat].get_item_metadata(index))
	state.phrase.set_melody(bar, beat, pc)
	call_deferred("_refresh_bar_after_edit", bar)

func _refresh_bar_after_edit(bar: int) -> void:
	if _grid == null:
		return
	_updating = true
	_rebuild_melody_options(bar, int(state.root_pc), str(state.mode_id), bool(state.flat_display))
	_update_summary()
	_updating = false

func _on_tempo_changed(value: float) -> void:
	if _updating:
		return
	state.bpm = clampi(int(round(value)), 50, 160)

func _on_play_pressed() -> void:
	if audio == null:
		return
	var events = state.phrase.to_events(int(state.root_pc), str(state.mode_id))
	if events.is_empty():
		_message_label.text = "Фраза пуста: добавьте аккорд или ноту."
		_message_label.add_theme_color_override("font_color", UiTheme.TENSION)
		return
	audio.play_phrase(events, float(state.bpm))
	_message_label.text = "Звучит фраза (темп %d BPM)." % int(state.bpm)
	_message_label.add_theme_color_override("font_color", UiTheme.MUTED)

func _on_stop_pressed() -> void:
	if audio != null:
		audio.stop()
	_message_label.text = "Остановлено."
	_message_label.add_theme_color_override("font_color", UiTheme.MUTED)

func _on_clear_pressed() -> void:
	if _updating:
		return
	state.phrase.clear()
	if audio != null:
		audio.stop()
	_message_label.text = "Фраза очищена."
	_message_label.add_theme_color_override("font_color", UiTheme.MUTED)
	refresh()
