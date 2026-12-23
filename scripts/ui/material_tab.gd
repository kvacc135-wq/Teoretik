extends ScrollContainer

const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const MusicData = preload("res://scripts/music/music_data.gd")
const Theory = preload("res://scripts/music/theory.gd")
const HelpLink = preload("res://scripts/ui/help_link.gd")
const GlossaryText = preload("res://scripts/ui/glossary_text.gd")

var state = null
var audio = null

var _root_buttons: Array = []
var _root_interval_labels: Array = []
var _filter_btn: Button = null
var _chord_option: OptionButton = null
var _chord_desc = null
var _inversion_option: OptionButton = null
var _inversion_desc = null
var _chord_title: Label = null
var _notes_flow: HFlowContainer = null
var _sound_label: Label = null
var _play_note_btn: Button = null
var _play_chord_btn: Button = null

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

	content.add_child(UiTheme.make_label("Нота и аккорд", 22, UiTheme.TEXT, false))
	content.add_child(UiTheme.make_label("Выберите основную ноту (тонику) и тип аккорда. Приложение покажет ноты аккорда и поможет подобрать лады. Все рекомендации — подсказки, а не единственно верные правила.", 15, UiTheme.MUTED))

	# Основная нота.
	var root_panel = UiTheme.make_panel(UiTheme.PANEL, 14, 12, 8)
	content.add_child(root_panel)
	var root_box = VBoxContainer.new()
	root_box.add_theme_constant_override("separation", 8)
	root_panel.add_child(root_box)
	var root_header = HBoxContainer.new()
	root_header.add_theme_constant_override("separation", 8)
	root_box.add_child(root_header)
	var root_title = HelpLink.make_link_button("1. Основная нота (тоника)", 17, UiTheme.TEXT, "mode_scale_key", state, "Тоника — главная нота: относительно неё мы слушаем лад и строим аккорд. Нажмите, чтобы открыть справку.")
	root_header.add_child(root_title)
	var root_spacer = Control.new()
	root_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_header.add_child(root_spacer)
	_filter_btn = Button.new()
	_filter_btn.toggle_mode = true
	_filter_btn.button_pressed = false
	_filter_btn.text = "Показать только ноты аккорда"
	_filter_btn.tooltip_text = "Оставить в сетке только ноты выбранного аккорда на тех же местах и подписать интервалы от корня. Остальные ноты скрываются, их места сохраняются."
	_filter_btn.toggled.connect(_on_filter_toggled)
	root_header.add_child(_filter_btn)

	var root_grid = GridContainer.new()
	root_grid.columns = 6
	root_grid.add_theme_constant_override("h_separation", 6)
	root_grid.add_theme_constant_override("v_separation", 6)
	root_box.add_child(root_grid)
	var group = ButtonGroup.new()
	for pc in range(12):
		var cell = VBoxContainer.new()
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.add_theme_constant_override("separation", 2)
		root_grid.add_child(cell)
		var btn = Button.new()
		btn.toggle_mode = true
		btn.button_group = group
		btn.custom_minimum_size = Vector2(118, 38)
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.tooltip_text = "Выбрать эту ноту как основную (тонику)"
		btn.pressed.connect(_on_root_pressed.bind(pc))
		cell.add_child(btn)
		_root_buttons.append(btn)
		var interval_label = UiTheme.make_label("", 12, UiTheme.MUTED, false)
		interval_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		interval_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		interval_label.custom_minimum_size = Vector2(0, 18)
		interval_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		HelpLink.bind_label_help(interval_label, state)
		cell.add_child(interval_label)
		_root_interval_labels.append(interval_label)

	# Тип аккорда.
	var chord_panel = UiTheme.make_panel(UiTheme.PANEL, 14, 12, 8)
	content.add_child(chord_panel)
	var chord_box = VBoxContainer.new()
	chord_box.add_theme_constant_override("separation", 8)
	chord_panel.add_child(chord_box)
	var chord_title = HelpLink.make_link_button("2. Тип аккорда", 17, UiTheme.TEXT, "chord_basics", state, "Аккорд — несколько нот, звучащих вместе. Нажмите, чтобы открыть справку.")
	chord_box.add_child(chord_title)
	_chord_option = OptionButton.new()
	_chord_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chord_option.tooltip_text = "Выберите тип аккорда: мажорный, минорный, уменьшённый, увеличенный, sus2, sus4 или септаккорд."
	for chord in MusicData.CHORD_TYPES:
		_chord_option.add_item(str(chord["name"]))
		_chord_option.set_item_metadata(_chord_option.item_count - 1, str(chord["id"]))
	_chord_option.item_selected.connect(_on_chord_selected)
	chord_box.add_child(_chord_option)
	_chord_desc = GlossaryText.new()
	chord_box.add_child(_chord_desc)

	# Форма аккорда (обращение).
	var inversion_panel = UiTheme.make_panel(UiTheme.PANEL, 14, 12, 8)
	content.add_child(inversion_panel)
	var inversion_box = VBoxContainer.new()
	inversion_box.add_theme_constant_override("separation", 8)
	inversion_panel.add_child(inversion_box)
	var inversion_title = HelpLink.make_link_button("3. Форма аккорда (обращение)", 17, UiTheme.TEXT, "inversions", state, "Обращение — тот же аккорд, но с другой нижней нотой. Нажмите, чтобы открыть справку.")
	inversion_box.add_child(inversion_title)
	_inversion_option = OptionButton.new()
	_inversion_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inversion_option.tooltip_text = "Выберите форму аккорда: основной вид или обращение. Для трезвучий доступны основной вид и два обращения, для септаккордов — ещё и третье."
	_inversion_option.item_selected.connect(_on_inversion_selected)
	inversion_box.add_child(_inversion_option)
	_inversion_desc = GlossaryText.new()
	inversion_box.add_child(_inversion_desc)
	inversion_box.add_child(UiTheme.make_label("Форма применяется к прослушиванию на этой вкладке. В редакторе фразы обращения подбираются автоматически галочкой «Аккорды в одной октаве».", 13, UiTheme.MUTED))

	# Результат.
	var result_panel = UiTheme.make_panel(UiTheme.PANEL_ALT, 14, 12, 8)
	content.add_child(result_panel)
	var result_box = VBoxContainer.new()
	result_box.add_theme_constant_override("separation", 8)
	result_panel.add_child(result_box)
	_chord_title = UiTheme.make_label("", 20, UiTheme.CHORD)
	result_box.add_child(_chord_title)
	var notes_title = HelpLink.make_link_button("Ноты аккорда:", 15, UiTheme.TEXT, "chord_basics", state, "Справка: аккорды и их ноты")
	result_box.add_child(notes_title)
	_notes_flow = HFlowContainer.new()
	_notes_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_notes_flow.add_theme_constant_override("h_separation", 8)
	_notes_flow.add_theme_constant_override("v_separation", 8)
	result_box.add_child(_notes_flow)
	_sound_label = UiTheme.make_label("", 14, UiTheme.TEXT)
	result_box.add_child(_sound_label)
	result_box.add_child(UiTheme.make_label("Обозначения: b — бемоль, # — диез. Октавы для звучания выбираются в шапке.", 13, UiTheme.MUTED))

	if audio != null:
		var buttons = HBoxContainer.new()
		buttons.add_theme_constant_override("separation", 8)
		result_box.add_child(buttons)
		_play_note_btn = Button.new()
		_play_note_btn.text = "▶ Нота"
		_play_note_btn.tooltip_text = "Прослушать выбранную основную ноту (октава мелодии выбирается в шапке)."
		_play_note_btn.pressed.connect(_on_play_note)
		buttons.add_child(_play_note_btn)
		_play_chord_btn = Button.new()
		_play_chord_btn.text = "▶ Аккорд"
		_play_chord_btn.tooltip_text = "Прослушать выбранный аккорд (октава аккордов выбирается в шапке)."
		_play_chord_btn.pressed.connect(_on_play_chord)
		buttons.add_child(_play_chord_btn)

func refresh() -> void:
	if _chord_title == null or state == null:
		return
	var flat = bool(state.flat_display)
	for pc in range(12):
		var btn = _root_buttons[pc]
		btn.text = Theory.note_label(pc, flat)
		btn.set_pressed_no_signal(pc == int(state.root_pc))

	for i in range(_chord_option.item_count):
		if str(_chord_option.get_item_metadata(i)) == str(state.chord_id):
			_chord_option.select(i)
			break

	var root = int(state.root_pc)
	var chord_id = str(state.chord_id)
	var chord = MusicData.chord_by_id(chord_id)
	var desc_markup = str(chord.get("desc_help", str(chord["desc"])))
	_chord_desc.setup("Что это: " + desc_markup, 14, UiTheme.MUTED, Callable(state, "request_help"))
	var symbol = Theory.chord_symbol(root, chord_id, flat)
	_chord_title.text = "Аккорд %s: %s, %s" % [
		symbol,
		Theory.note_label(root, flat),
		str(chord["name"]).to_lower()
	]

	var chord_pcs = Theory.chord_pcs(root, chord_id)
	_refresh_inversion_options(chord_id, chord_pcs, flat)
	_apply_root_filter(root, chord_id, chord_pcs, flat)

	UiTheme.clear_children(_notes_flow)
	for pc in chord_pcs:
		var chip = HelpLink.make_help_chip("● " + Theory.note_label(int(pc), flat), UiTheme.CHORD_BG, UiTheme.CHORD_FG, "notes_octaves", state, "Справка: ноты и октавы")
		_notes_flow.add_child(chip)

	var note_midi = Theory.note_midi(root, int(state.melody_octave))
	var chord_midis = _chord_midis()
	var chord_names = _midi_names(chord_midis, flat)
	var bass_label = Theory.midi_note_label(int(chord_midis[0]), flat)
	var inversion = int(state.chord_inversion)
	_sound_label.text = "Прозвучит: нота — %s (октава %d); аккорд — %s · %s, в басу %s (октава %d)." % [
		Theory.midi_note_label(note_midi, flat),
		int(state.melody_octave),
		chord_names,
		Theory.inversion_name(inversion),
		bass_label,
		int(state.chord_octave)
	]
	_sound_label.tooltip_text = "Ноты с октавами, которые реально прозвучат при нажатии кнопок ниже. В октаве 5 ноты выше B5 играются сэмплом на октаву ниже с ускорением ×2."

func _apply_root_filter(root: int, chord_id: String, chord_pcs: Array, flat: bool) -> void:
	if _filter_btn == null:
		return
	var filter_on = _filter_btn.button_pressed
	if filter_on:
		_filter_btn.text = "Показать все 12 нот"
	else:
		_filter_btn.text = "Показать только ноты аккорда"

	var root_names = Theory.chord_root_intervals(chord_id)
	var intervals = MusicData.chord_by_id(chord_id)["intervals"]
	var chord_symbol = Theory.chord_symbol(root, chord_id, flat)

	for pc in range(12):
		var btn = _root_buttons[pc]
		var label = _root_interval_labels[pc]
		var found_index = -1
		for i in range(chord_pcs.size()):
			if int(chord_pcs[i]) == pc:
				found_index = i
				break
		if filter_on and found_index < 0:
			btn.modulate = Color(1, 1, 1, 0)
			btn.disabled = true
			btn.focus_mode = Control.FOCUS_NONE
			btn.mouse_filter = Control.MOUSE_FILTER_IGNORE
			label.text = ""
			HelpLink.set_label_help(label, "", UiTheme.MUTED)
			label.modulate = Color(1, 1, 1, 0)
			continue

		btn.modulate = Color(1, 1, 1, 1)
		btn.disabled = false
		btn.focus_mode = Control.FOCUS_ALL
		btn.mouse_filter = Control.MOUSE_FILTER_STOP
		label.modulate = Color(1, 1, 1, 1)
		if filter_on and found_index >= 0:
			var interval_name = str(root_names[found_index]) if found_index < root_names.size() else "нота аккорда"
			label.text = interval_name
			var colors = UiTheme.interval_colors(Theory.interval_family(interval_name))
			HelpLink.set_label_help(label, HelpLink.article_for_interval(interval_name), colors[1])
			label.tooltip_text = "Справка: " + interval_name
			if interval_name == "основной тон":
				btn.tooltip_text = "Нота %s — основной тон (корень) аккорда %s." % [Theory.note_label(pc, flat), chord_symbol]
			else:
				btn.tooltip_text = "Нота %s: %s (%s) от корня, %s." % [
					Theory.note_label(pc, flat),
					interval_name,
					Theory.interval_short(interval_name),
					Theory.semitones_text(int(intervals[found_index]))
				]
		else:
			label.text = ""
			HelpLink.set_label_help(label, "", UiTheme.MUTED)
			btn.tooltip_text = "Выбрать эту ноту как основную (тонику)"

func _on_filter_toggled(_enabled: bool) -> void:
	if _chord_title == null or state == null:
		return
	refresh()

func _refresh_inversion_options(chord_id: String, chord_pcs: Array, flat: bool) -> void:
	_inversion_option.set_block_signals(true)
	_inversion_option.clear()
	var count = Theory.chord_tone_count(chord_id)
	for inv in range(count):
		var bass_pc = int(chord_pcs[inv])
		_inversion_option.add_item("%s — в басу: %s" % [Theory.inversion_name(inv), Theory.note_label(bass_pc, flat)])
		_inversion_option.set_item_metadata(_inversion_option.item_count - 1, inv)
	_select_inversion_option(int(state.chord_inversion))
	_inversion_option.set_block_signals(false)
	_inversion_desc.setup(_inversion_text(chord_id, chord_pcs, int(state.chord_inversion), flat), 14, UiTheme.MUTED, Callable(state, "request_help"))

func _select_inversion_option(value: int) -> void:
	for i in range(_inversion_option.item_count):
		if int(_inversion_option.get_item_metadata(i)) == value:
			_inversion_option.select(i)
			return
	if _inversion_option.item_count > 0:
		_inversion_option.select(0)

func _inversion_text(chord_id: String, chord_pcs: Array, inversion: int, flat: bool) -> String:
	var bass_short = Theory.short_name(int(chord_pcs[inversion]), flat)
	if inversion == 0:
		return "[[inversions|Основной вид]]: в басу — основной тон (%s). [[chord_basics|Аккорд]] построен от корня вверх; это исходная форма. Ощущение устойчивости — распространённая ассоциация, а не правило." % bass_short
	if inversion == 1:
		return "[[inversions|1-е обращение]]: в басу — %s (%s). Это тот же [[chord_basics|аккорд]], но нижняя нота другая; часто звучит мягче и менее устойчиво, чем основной вид (распространённая ассоциация)." % [Theory.chord_tone_role(chord_id, 1), bass_short]
	if inversion == 2:
		return "[[inversions|2-е обращение]]: в басу — квинта (%s). Тот же [[chord_basics|аккорд]] с другой опорой внизу; часто воспринимается как менее устойчивый, «парящий» (распространённая ассоциация)." % bass_short
	return "[[inversions|3-е обращение]]: в басу — септима (%s). Самый неустойчивый вид септаккорда: седьмая ступень в басу обычно стремится разрешиться вниз (подсказка, не правило)." % bass_short

func _midi_names(midis: Array, flat: bool) -> String:
	var names = []
	for midi in midis:
		names.append(Theory.midi_note_label(int(midi), flat))
	return ", ".join(names)

func _on_root_pressed(pc: int) -> void:
	state.set_root(pc)

func _on_chord_selected(index: int) -> void:
	var id = str(_chord_option.get_item_metadata(index))
	state.set_chord(id)

func _on_inversion_selected(index: int) -> void:
	state.set_chord_inversion(int(_inversion_option.get_item_metadata(index)))

func _chord_midis() -> Array:
	return Theory.inversion_midis(int(state.root_pc), str(state.chord_id), int(state.chord_inversion), int(state.chord_octave))

func _on_play_note() -> void:
	if audio != null:
		audio.play_note(Theory.note_midi(int(state.root_pc), int(state.melody_octave)))

func _on_play_chord() -> void:
	if audio != null:
		audio.play_chord(_chord_midis())
