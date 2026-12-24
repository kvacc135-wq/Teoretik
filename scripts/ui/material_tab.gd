extends ScrollContainer

const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const MusicData = preload("res://scripts/music/music_data.gd")
const Theory = preload("res://scripts/music/theory.gd")
const HelpLink = preload("res://scripts/ui/help_link.gd")
const GlossaryText = preload("res://scripts/ui/glossary_text.gd")
const Loc = preload("res://scripts/i18n/loc.gd")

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

	content.add_child(UiTheme.make_label(Loc.t("Нота и аккорд", "Note & Chord"), 22, UiTheme.TEXT, false))
	content.add_child(UiTheme.make_label(Loc.t("Выберите основную ноту (тонику) и тип аккорда. Приложение покажет ноты аккорда и поможет подобрать лады. Все рекомендации — подсказки, а не единственно верные правила.", "Choose a root note (tonic) and a chord type. The app shows the chord tones and helps you find suitable modes. All recommendations are hints, not the only correct rules."), 15, UiTheme.MUTED))

	# Основная нота.
	var root_panel = UiTheme.make_panel(UiTheme.PANEL, 14, 12, 8)
	content.add_child(root_panel)
	var root_box = VBoxContainer.new()
	root_box.add_theme_constant_override("separation", 8)
	root_panel.add_child(root_box)
	var root_header = HBoxContainer.new()
	root_header.add_theme_constant_override("separation", 8)
	root_box.add_child(root_header)
	var root_title = HelpLink.make_link_button(Loc.t("1. Основная нота (тоника)", "1. Root note (tonic)"), 17, UiTheme.TEXT, "mode_scale_key", state, Loc.t("Тоника — главная нота: относительно неё мы слушаем лад и строим аккорд. Нажмите, чтобы открыть справку.", "The tonic is the home note: we hear the mode and build the chord relative to it. Click to open Help."))
	root_header.add_child(root_title)
	var root_spacer = Control.new()
	root_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_header.add_child(root_spacer)
	_filter_btn = Button.new()
	_filter_btn.toggle_mode = true
	_filter_btn.button_pressed = false
	_filter_btn.text = Loc.t("Показать только ноты аккорда", "Show chord tones only")
	_filter_btn.tooltip_text = Loc.t("Оставить в сетке только ноты выбранного аккорда на тех же местах и подписать интервалы от корня. Остальные ноты скрываются, их места сохраняются.", "Hide all notes that are not in the selected chord, keep the chord tones in place and label their intervals from the root.")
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
		btn.tooltip_text = Loc.t("Выбрать эту ноту как основную (тонику)", "Choose this note as the root (tonic)")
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
	var chord_title = HelpLink.make_link_button(Loc.t("2. Тип аккорда", "2. Chord type"), 17, UiTheme.TEXT, "chord_basics", state, Loc.t("Аккорд — несколько нот, звучащих вместе. Нажмите, чтобы открыть справку.", "A chord is several notes sounding together. Click to open Help."))
	chord_box.add_child(chord_title)
	_chord_option = OptionButton.new()
	_chord_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_chord_option.tooltip_text = Loc.t("Выберите тип аккорда: мажорный, минорный, уменьшённый, увеличенный, sus2, sus4 или септаккорд.", "Choose the chord type: major, minor, diminished, augmented, sus2, sus4 or a seventh chord.")
	for chord in MusicData.CHORD_TYPES:
		_chord_option.add_item(Loc.field(chord, "name"))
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
	var inversion_title = HelpLink.make_link_button(Loc.t("3. Форма аккорда (обращение)", "3. Chord form (inversion)"), 17, UiTheme.TEXT, "inversions", state, Loc.t("Обращение — тот же аккорд, но с другой нижней нотой. Нажмите, чтобы открыть справку.", "An inversion is the same chord with a different lowest note. Click to open Help."))
	inversion_box.add_child(inversion_title)
	_inversion_option = OptionButton.new()
	_inversion_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_inversion_option.tooltip_text = Loc.t("Выберите форму аккорда: основной вид или обращение. Для трезвучий доступны основной вид и два обращения, для септаккордов — ещё и третье.", "Choose the chord form: root position or an inversion. Triads have root position and two inversions; seventh chords also have a third inversion.")
	_inversion_option.item_selected.connect(_on_inversion_selected)
	inversion_box.add_child(_inversion_option)
	_inversion_desc = GlossaryText.new()
	inversion_box.add_child(_inversion_desc)
	inversion_box.add_child(UiTheme.make_label(Loc.t("Форма применяется к прослушиванию на этой вкладке. В редакторе фразы обращения подбираются автоматически галочкой «Аккорды в одной октаве».", "The chord form applies to playback on this tab. In the Phrase Editor, inversions are chosen automatically by the “Chords in one octave” option."), 13, UiTheme.MUTED))

	# Результат.
	var result_panel = UiTheme.make_panel(UiTheme.PANEL_ALT, 14, 12, 8)
	content.add_child(result_panel)
	var result_box = VBoxContainer.new()
	result_box.add_theme_constant_override("separation", 8)
	result_panel.add_child(result_box)
	_chord_title = UiTheme.make_label("", 20, UiTheme.CHORD)
	result_box.add_child(_chord_title)
	var notes_title = HelpLink.make_link_button(Loc.t("Ноты аккорда:", "Chord tones:"), 15, UiTheme.TEXT, "chord_basics", state, Loc.t("Справка: аккорды и их ноты", "Help: chords and their notes"))
	result_box.add_child(notes_title)
	_notes_flow = HFlowContainer.new()
	_notes_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_notes_flow.add_theme_constant_override("h_separation", 8)
	_notes_flow.add_theme_constant_override("v_separation", 8)
	result_box.add_child(_notes_flow)
	_sound_label = UiTheme.make_label("", 14, UiTheme.TEXT)
	result_box.add_child(_sound_label)
	result_box.add_child(UiTheme.make_label(Loc.t("Обозначения: b — бемоль, # — диез. Октавы для звучания выбираются в шапке.", "Symbols: b — flat, # — sharp. Sound octaves are selected in the header."), 13, UiTheme.MUTED))

	if audio != null:
		var buttons = HBoxContainer.new()
		buttons.add_theme_constant_override("separation", 8)
		result_box.add_child(buttons)
		_play_note_btn = Button.new()
		_play_note_btn.text = Loc.t("▶ Нота", "▶ Note")
		_play_note_btn.tooltip_text = Loc.t("Прослушать выбранную основную ноту (октава мелодии и источник звука выбираются в шапке).", "Play the selected root note (melody octave and sound source are chosen in the header).")
		_play_note_btn.pressed.connect(_on_play_note)
		buttons.add_child(_play_note_btn)
		_play_chord_btn = Button.new()
		_play_chord_btn.text = Loc.t("▶ Аккорд", "▶ Chord")
		_play_chord_btn.tooltip_text = Loc.t("Прослушать выбранный аккорд (октава аккордов и источник звука выбираются в шапке).", "Play the selected chord (chord octave and sound source are chosen in the header).")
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
	var desc_markup = Loc.field(chord, "desc_help")
	if desc_markup == "":
		desc_markup = Loc.field(chord, "desc")
	_chord_desc.setup(Loc.t("Что это: ", "What it is: ") + desc_markup, 14, UiTheme.MUTED, Callable(state, "request_help"))
	var symbol = Theory.chord_symbol(root, chord_id, flat)
	_chord_title.text = Loc.t(
		"Аккорд {symbol}: {note}, {type}",
		"Chord {symbol}: {type}",
		{"symbol": symbol, "note": Theory.note_label(root, flat), "type": Loc.field(chord, "name").to_lower()}
	)

	var chord_pcs = Theory.chord_pcs(root, chord_id)
	_refresh_inversion_options(chord_id, chord_pcs, flat)
	_apply_root_filter(root, chord_id, chord_pcs, flat)

	UiTheme.clear_children(_notes_flow)
	for pc in chord_pcs:
		var chip = HelpLink.make_help_chip("● " + Theory.note_label(int(pc), flat), UiTheme.CHORD_BG, UiTheme.CHORD_FG, "notes_octaves", state, Loc.t("Справка: ноты и октавы", "Help: notes and octaves"))
		_notes_flow.add_child(chip)

	var note_midi = Theory.note_midi(root, int(state.melody_octave))
	var chord_midis = _chord_midis()
	var chord_names = _midi_names(chord_midis, flat)
	var bass_label = Theory.midi_note_label(int(chord_midis[0]), flat)
	var inversion = int(state.chord_inversion)
	_sound_label.text = Loc.t(
		"Прозвучит: нота — {note} (октава {melody_oct}); аккорд — {chord} · {inversion}, в басу {bass} (октава {chord_oct}).",
		"Will sound: note — {note} (octave {melody_oct}); chord — {chord} · {inversion}, bass {bass} (octave {chord_oct}).",
		{
			"note": Theory.midi_note_label(note_midi, flat),
			"melody_oct": int(state.melody_octave),
			"chord": chord_names,
			"inversion": Theory.inversion_name(inversion),
			"bass": bass_label,
			"chord_oct": int(state.chord_octave)
		}
	)
	_sound_label.tooltip_text = Loc.t("Ноты с октавами, которые реально прозвучат при нажатии кнопок ниже. Басс-секвенсор (435 Гц): ноты выше B5 играются сэмплом на октаву ниже с ускорением ×2. Гитара (440 Гц): ноты выше E5 играются сдвинутым гитарным сэмплом; выбранная октава сохраняется.", "The notes and octaves that will actually sound when you press the buttons below. Bass sequencer (435 Hz): notes above B5 use a sample one octave lower at ×2 speed. Guitar (440 Hz): notes above E5 use a shifted guitar sample; the chosen octave is always preserved.")

func _apply_root_filter(root: int, chord_id: String, chord_pcs: Array, flat: bool) -> void:
	if _filter_btn == null:
		return
	var filter_on = _filter_btn.button_pressed
	if filter_on:
		_filter_btn.text = Loc.t("Показать все 12 нот", "Show all 12 notes")
	else:
		_filter_btn.text = Loc.t("Показать только ноты аккорда", "Show chord tones only")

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
			var interval_text = Theory.interval_display(interval_name)
			label.text = interval_text
			var colors = UiTheme.interval_colors(Theory.interval_family(interval_name))
			HelpLink.set_label_help(label, HelpLink.article_for_interval(interval_name), colors[1])
			label.tooltip_text = Loc.t("Справка: ", "Help: ") + interval_text
			if interval_name == "основной тон":
				btn.tooltip_text = Loc.t("Нота {note} — основной тон (корень) аккорда {chord}.", "Note {note} is the root of chord {chord}.", {"note": Theory.note_label(pc, flat), "chord": chord_symbol})
			else:
				btn.tooltip_text = Loc.t(
					"Нота {note}: {interval} ({short}) от корня, {semitones}.",
					"Note {note}: {interval} ({short}) from the root, {semitones}.",
					{
						"note": Theory.note_label(pc, flat),
						"interval": interval_text,
						"short": Theory.interval_short(interval_name),
						"semitones": Theory.semitones_text(int(intervals[found_index]))
					}
				)
		else:
			label.text = ""
			HelpLink.set_label_help(label, "", UiTheme.MUTED)
			btn.tooltip_text = Loc.t("Выбрать эту ноту как основную (тонику)", "Choose this note as the root (tonic)")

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
		_inversion_option.add_item(Loc.t("{name} — в басу: {note}", "{name} — bass: {note}", {"name": Theory.inversion_name(inv), "note": Theory.note_label(bass_pc, flat)}))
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
		return Loc.t(
			"[[inversions|Основной вид]]: в басу — основной тон ({bass}). [[chord_basics|Аккорд]] построен от корня вверх; это исходная форма. Ощущение устойчивости — распространённая ассоциация, а не правило.",
			"[[inversions|Root position]]: the bass is the root ({bass}). The [[chord_basics|chord]] is built upward from the root; this is the basic form. Feeling stable is a common association, not a rule.",
			{"bass": bass_short}
		)
	if inversion == 1:
		return Loc.t(
			"[[inversions|1-е обращение]]: в басу — {role} ({bass}). Это тот же [[chord_basics|аккорд]], но нижняя нота другая; часто звучит мягче и менее устойчиво, чем основной вид (распространённая ассоциация).",
			"[[inversions|1st inversion]]: the bass is the {role} ({bass}). It is the same [[chord_basics|chord]], but with a different lowest note; it often sounds softer and less grounded than root position (a common association).",
			{"role": Theory.chord_tone_role(chord_id, 1), "bass": bass_short}
		)
	if inversion == 2:
		return Loc.t(
			"[[inversions|2-е обращение]]: в басу — квинта ({bass}). Тот же [[chord_basics|аккорд]] с другой опорой внизу; часто воспринимается как менее устойчивый, «парящий» (распространённая ассоциация).",
			"[[inversions|2nd inversion]]: the bass is the fifth ({bass}). The same [[chord_basics|chord]] with a different anchor below; it is often heard as less stable and more “floating” (a common association).",
			{"bass": bass_short}
		)
	return Loc.t(
		"[[inversions|3-е обращение]]: в басу — септима ({bass}). Самый неустойчивый вид септаккорда: седьмая ступень в басу обычно стремится разрешиться вниз (подсказка, не правило).",
		"[[inversions|3rd inversion]]: the bass is the seventh ({bass}). This is the least stable form of a seventh chord: the seventh in the bass usually wants to resolve downward (a hint, not a rule).",
		{"bass": bass_short}
	)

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
		audio.play_note(Theory.note_midi(int(state.root_pc), int(state.melody_octave)), str(state.sound_source))

func _on_play_chord() -> void:
	if audio != null:
		audio.play_chord(_chord_midis(), str(state.sound_source), int(state.chord_delay_ms))
