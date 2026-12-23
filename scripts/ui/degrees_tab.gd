extends ScrollContainer

const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const Theory = preload("res://scripts/music/theory.gd")
const Recommendations = preload("res://scripts/music/recommendations.gd")
const HelpLink = preload("res://scripts/ui/help_link.gd")
const GlossaryText = preload("res://scripts/ui/glossary_text.gd")
const Loc = preload("res://scripts/i18n/loc.gd")

const ROLE_TERMS = {
	"tonic chord": "harmonic_functions",
	"dominant color": "harmonic_functions",
	"subdominant area": "harmonic_functions",
	"leading tone": "scale_degrees",
	"tonic": "mode_scale_key",
	"modes": "mode_scale_key",
	"mode": "mode_scale_key",
	"chords": "chord_basics",
	"chord": "chord_basics",
	"triads": "triads",
	"triad": "triads",
	"seventh chords": "sevenths",
	"seventh chord": "sevenths",
	"inversions": "inversions",
	"inversion": "inversions",
	"cadences": "cadences",
	"cadence": "cadences",
	"тонический аккорд": "harmonic_functions",
	"доминантовая краска": "harmonic_functions",
	"субдоминантовая зона": "harmonic_functions",
	"вводный тон": "scale_degrees",
	"тоника": "mode_scale_key",
	"тоники": "mode_scale_key",
	"тонике": "mode_scale_key",
	"тоникой": "mode_scale_key",
	"лад": "mode_scale_key",
	"лада": "mode_scale_key",
	"ладу": "mode_scale_key",
	"ладе": "mode_scale_key",
	"ладов": "mode_scale_key",
	"аккорд": "chord_basics",
	"аккорда": "chord_basics",
	"аккорды": "chord_basics",
	"аккордов": "chord_basics",
	"аккордом": "chord_basics",
	"трезвучие": "triads",
	"трезвучия": "triads",
	"трезвучием": "triads",
	"септаккорд": "sevenths",
	"септаккорда": "sevenths",
	"обращение": "inversions",
	"обращения": "inversions",
	"каденция": "cadences",
	"каденции": "cadences"
}

var state = null
var audio = null

var _mode_label: Label = null
var _warning_label: Label = null
var _rows_box: VBoxContainer = null
var _cadence_box: VBoxContainer = null

func _make_body(markup: String, base_size: int = 14, base_color: Color = Color(0.910, 0.925, 0.953)) -> GlossaryText:
	var body = GlossaryText.new()
	body.setup(markup, base_size, base_color, Callable(state, "request_help"))
	return body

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

	content.add_child(HelpLink.make_link_button(Loc.t("Ступени", "Degrees"), 22, UiTheme.TEXT, "scale_degrees", state, Loc.t("Справка: ступени лада", "Help: scale degrees")))
	content.add_child(_make_body(Loc.t("[[scale_degrees|Ступени]] — это шаги [[mode_scale_key|лада]] от [[mode_scale_key|тоники]]: I — первая нота, II — вторая и так далее. У каждой ступени есть свой [[chord_basics|аккорд]]. [[harmonic_functions|Роли и советы]] ниже — подсказки, а не жёсткие правила: эффект зависит от лада, аккорда, ритма и контекста.", "[[scale_degrees|Scale degrees]] are the steps of a [[mode_scale_key|mode]] from its [[mode_scale_key|tonic]]: I is the first note, II the second, and so on. Each degree has its own [[chord_basics|chord]]. The [[harmonic_functions|roles and tips]] below are hints, not rigid rules: the effect depends on the mode, chord, rhythm and context."), 15, UiTheme.MUTED))

	_mode_label = UiTheme.make_label("", 15, UiTheme.ACCENT)
	content.add_child(_mode_label)
	_warning_label = UiTheme.make_label("", 14, UiTheme.TENSION)
	content.add_child(_warning_label)

	content.add_child(HelpLink.make_link_button(Loc.t("Ступени лада", "Scale degrees"), 18, UiTheme.TEXT, "scale_degrees", state, Loc.t("Справка: ступени лада", "Help: scale degrees")))
	_rows_box = VBoxContainer.new()
	_rows_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_rows_box.add_theme_constant_override("separation", 6)
	content.add_child(_rows_box)

	content.add_child(HelpLink.make_link_button(Loc.t("Варианты завершения", "Cadence ideas"), 18, UiTheme.TEXT, "cadences", state, Loc.t("Справка: каденции и завершения", "Help: cadences and endings")))
	content.add_child(_make_body(Loc.t("Типовые обороты, которые ведут к [[mode_scale_key|тонике]]. Это подсказки: один и тот же оборот может звучать по-разному в зависимости от ритма, мелодии, расположения аккордов и контекста. Подробнее: [[cadences|каденции]] · [[harmonic_functions|функции ступеней]].", "Typical turns that lead to the [[mode_scale_key|tonic]]. These are hints: the same turn can sound different depending on rhythm, melody, chord voicing and context. More: [[cadences|cadences]] · [[harmonic_functions|functions of scale degrees]]."), 14, UiTheme.MUTED))
	_cadence_box = VBoxContainer.new()
	_cadence_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_cadence_box.add_theme_constant_override("separation", 6)
	content.add_child(_cadence_box)

func refresh() -> void:
	if _rows_box == null or state == null:
		return
	var flat = bool(state.flat_display)
	var tonic = int(state.root_pc)
	var mode_id = str(state.mode_id)

	_mode_label.text = Loc.t("Активный лад: {mode}. Выбрать другой лад можно во вкладке «Гаммы и лады».", "Active mode: {mode}. You can choose another mode on the Scales & Modes tab.", {"mode": Theory.mode_label(tonic, mode_id, flat)})

	var warnings = []
	var fit = state.fit_for_mode(mode_id)
	if not fit.is_empty() and not bool(fit["full"]):
		var missing_names = []
		for pc in fit["missing"]:
			missing_names.append(Theory.short_name(int(pc), flat))
		warnings.append(Loc.t("Аккорд {chord} не входит в этот лад полностью (не хватает: {missing}).", "Chord {chord} is not fully contained in this mode (missing: {missing}).", {"chord": Theory.chord_symbol(tonic, str(state.chord_id), flat), "missing": ", ".join(missing_names)}))
	var matches = Recommendations.selected_chord_matches(tonic, mode_id, tonic, str(state.chord_id))
	if matches.is_empty():
		warnings.append(Loc.t("Аккорд {chord} не совпадает ни с одной ступенью (ни с трезвучием, ни с септаккордом) этого лада; таблица ниже описывает ступени самого лада.", "Chord {chord} does not match any degree (neither a triad nor a seventh chord) of this mode; the table below describes the mode's own degrees.", {"chord": Theory.chord_symbol(tonic, str(state.chord_id), flat)}))
	_warning_label.text = " ".join(warnings)
	_warning_label.visible = warnings.size() > 0

	UiTheme.clear_children(_rows_box)
	for row in Recommendations.degree_rows(tonic, mode_id):
		var highlighted = (int(row["degree"]) in matches)
		_rows_box.add_child(_make_degree_row(row, highlighted, flat))

	UiTheme.clear_children(_cadence_box)
	for cand in Recommendations.cadence_suggestions(tonic, mode_id, flat):
		_cadence_box.add_child(_make_cadence_panel(cand))

func _chord_text(chord: Dictionary, flat: bool, kind: String) -> String:
	var root_pc = int(chord["root_pc"])
	var chord_type = chord["type"]
	if str(chord_type["id"]) == "":
		var names = []
		for pc in chord["pcs"]:
			names.append(Theory.short_name(int(pc), flat))
		return "%s: %s (%s)" % [kind, ", ".join(names), Loc.t("нет в справочнике аккордов", "not in the chord reference")]
	return "%s: %s — %s" % [kind, Theory.chord_symbol_from_type(root_pc, chord_type, flat), Loc.field(chord_type, "name").to_lower()]

func _make_degree_row(row: Dictionary, highlighted: bool, flat: bool) -> Control:
	var bg = UiTheme.PANEL_ALT
	if highlighted:
		bg = Color(0.200, 0.185, 0.125)
	var border = Color(0, 0, 0, 0)
	if highlighted:
		border = UiTheme.CHORD
	var panel = UiTheme.make_panel(bg, 12, 8, 8, border, 2)
	var box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)

	var top = HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	box.add_child(top)

	var roman = UiTheme.make_label(str(row["roman"]), 18, UiTheme.ACCENT, false)
	roman.custom_minimum_size = Vector2(38, 0)
	top.add_child(roman)
	var note = UiTheme.make_label(Theory.note_label(int(row["note_pc"]), flat), 15, UiTheme.TEXT, false)
	note.custom_minimum_size = Vector2(150, 0)
	top.add_child(note)
	var triad_label = UiTheme.make_label(_chord_text(row["triad"], flat, Loc.t("Трезвучие", "Triad")), 14, UiTheme.TEXT)
	triad_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(triad_label)
	var seventh_label = UiTheme.make_label(_chord_text(row["seventh"], flat, Loc.t("Септаккорд", "Seventh chord")), 14, UiTheme.MUTED)
	seventh_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(seventh_label)
	if highlighted:
		top.add_child(UiTheme.make_chip(Loc.t("Ваш аккорд", "Your chord"), UiTheme.CHORD_BG, UiTheme.CHORD_FG))

	var bottom = HBoxContainer.new()
	bottom.add_theme_constant_override("separation", 10)
	box.add_child(bottom)
	var role_colors = UiTheme.role_colors(str(row["role_key"]))
	var role_badge = HelpLink.make_help_chip(str(row["role_label"]), role_colors[0], role_colors[1], "harmonic_functions", state, Loc.t("Справка: функции и роли ступеней", "Help: functions and roles of scale degrees"))
	bottom.add_child(role_badge)
	var reason_markup = Loc.t("Почему: ", "Why: ") + HelpLink.markup_from_plain(str(row["reason"]), ROLE_TERMS) + Loc.t(" [[harmonic_functions|Подробнее о ролях]].", " [[harmonic_functions|More about roles]].")
	var reason = _make_body(reason_markup, 14, UiTheme.TEXT)
	reason.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bottom.add_child(reason)
	return panel

func _make_cadence_panel(cand: Dictionary) -> Control:
	var panel = UiTheme.make_panel(UiTheme.PANEL_ALT, 12, 10, 8)
	var box = VBoxContainer.new()
	box.add_theme_constant_override("separation", 4)
	panel.add_child(box)

	var top = HBoxContainer.new()
	top.add_theme_constant_override("separation", 10)
	box.add_child(top)
	var parts = []
	for i in range(cand["degrees"].size()):
		parts.append("%s — %s" % [str(cand["numerals"][i]), str(cand["chord_labels"][i])])
	var seq = UiTheme.make_label(" → ".join(parts), 17, UiTheme.ACCENT)
	seq.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(seq)
	top.add_child(HelpLink.make_help_chip(str(cand["strength"]), UiTheme.ACCENT_BG, UiTheme.ACCENT_FG, "cadences", state, Loc.t("Справка: каденции", "Help: cadences")))
	var reason_markup = Loc.t("Почему: ", "Why: ") + HelpLink.markup_from_plain(str(cand["reason"]), ROLE_TERMS) + Loc.t(" [[cadences|Подробнее о каденциях]].", " [[cadences|More about cadences]].")
	box.add_child(_make_body(reason_markup, 14, UiTheme.TEXT))
	return panel
