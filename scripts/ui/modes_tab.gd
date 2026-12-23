extends ScrollContainer

const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const MusicData = preload("res://scripts/music/music_data.gd")
const Theory = preload("res://scripts/music/theory.gd")
const Recommendations = preload("res://scripts/music/recommendations.gd")
const HelpLink = preload("res://scripts/ui/help_link.gd")
const GlossaryText = preload("res://scripts/ui/glossary_text.gd")
const Loc = preload("res://scripts/i18n/loc.gd")

const MODE_TERMS = {
	"ионийский": "mode_ionian",
	"дорийский": "mode_dorian",
	"фригийский": "mode_phrygian",
	"лидийский": "mode_lydian",
	"миксолидийский": "mode_mixolydian",
	"эолийский": "mode_aeolian",
	"локрийский": "mode_locrian",
	"Ionian": "mode_ionian",
	"Dorian": "mode_dorian",
	"Phrygian": "mode_phrygian",
	"Lydian": "mode_lydian",
	"Mixolydian": "mode_mixolydian",
	"Aeolian": "mode_aeolian",
	"Locrian": "mode_locrian"
}

var state = null
var audio = null

var _info_label: Label = null
var _mode_list: ItemList = null
var _detail_box: VBoxContainer = null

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

	content.add_child(HelpLink.make_link_button(Loc.t("Гаммы и лады", "Scales & Modes"), 22, UiTheme.TEXT, "mode_scale_key", state, Loc.t("Справка: лад, гамма и тональность", "Help: mode, scale and key")))
	content.add_child(_make_body(Loc.t("[[mode_scale_key|Лады]] построены от выбранной ноты. В списке сначала идут те, где есть все ноты аккорда, затем — неполные совпадения. [[mode_scale_key|Тоника + лад = тональность]]: например, до ионийский — это до мажор. Выбор лада — клик в списке; название лада в карточке открывает статью справки.", "[[mode_scale_key|Modes]] are built from the selected note. The list shows modes that contain all chord tones first, then partial matches. [[mode_scale_key|Tonic + mode = key]]: for example, C Ionian is C major. Click a mode in the list to select it; the mode name in the detail card opens the Help article."), 15, UiTheme.MUTED))
	_info_label = UiTheme.make_label("", 15, UiTheme.TEXT)
	content.add_child(_info_label)

	var columns = HBoxContainer.new()
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 12)
	content.add_child(columns)

	_mode_list = ItemList.new()
	_mode_list.custom_minimum_size = Vector2(390, 250)
	_mode_list.size_flags_horizontal = Control.SIZE_FILL
	_mode_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_mode_list.allow_reselect = false
	_mode_list.tooltip_text = Loc.t("Выберите лад, чтобы изучить его ноты, формулу и отличия. Выбранный лад используется на вкладках «Ступени» и «Редактор фразы».", "Select a mode to study its notes, formula and differences. The selected mode is used on the Degrees and Phrase Editor tabs.")
	_mode_list.item_selected.connect(_on_mode_selected)
	columns.add_child(_mode_list)

	var detail_panel = UiTheme.make_panel(UiTheme.PANEL, 14, 12, 8)
	detail_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(detail_panel)
	_detail_box = VBoxContainer.new()
	_detail_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_detail_box.add_theme_constant_override("separation", 8)
	detail_panel.add_child(_detail_box)

func refresh() -> void:
	if _mode_list == null or state == null:
		return
	var flat = bool(state.flat_display)
	var tonic = int(state.root_pc)

	_mode_list.set_block_signals(true)
	_mode_list.clear()
	var selected_index = -1
	for fit in state.fits:
		var fit_mode_id = str(fit["mode_id"])
		_mode_list.add_item(Loc.t("Подходит · {mode}", "Fits · {mode}", {"mode": Theory.mode_label(tonic, fit_mode_id, flat)}))
		var fit_index = _mode_list.item_count - 1
		_mode_list.set_item_metadata(fit_index, fit_mode_id)
		if fit_mode_id == str(state.mode_id):
			selected_index = fit_index
	for fit in state.partials:
		var partial_mode_id = str(fit["mode_id"])
		var missing_names = []
		for pc in fit["missing"]:
			missing_names.append(Theory.short_name(int(pc), flat))
		_mode_list.add_item(Loc.t("Не полностью · {mode} (нет {notes})", "Partial · {mode} (missing {notes})", {"mode": Theory.mode_label(tonic, partial_mode_id, flat), "notes": ", ".join(missing_names)}))
		var partial_index = _mode_list.item_count - 1
		_mode_list.set_item_metadata(partial_index, partial_mode_id)
		if partial_mode_id == str(state.mode_id):
			selected_index = partial_index
	if selected_index >= 0:
		_mode_list.select(selected_index)
	_mode_list.set_block_signals(false)

	if state.fits.size() > 0:
		var names = []
		for fit in state.fits:
			names.append(Theory.mode_label(tonic, str(fit["mode_id"]), flat))
		_info_label.text = Loc.t("Полных совпадений: {count}. Подходят: {names}. Остальные лады показаны как неполные — их нельзя считать полностью совместимыми.", "Full matches: {count}. Fitting modes: {names}. The other modes are shown as partial matches and are not fully compatible.", {"count": state.fits.size(), "names": "; ".join(names)})
		_info_label.add_theme_color_override("font_color", UiTheme.TEXT)
	else:
		_info_label.text = Loc.t("Полных совпадений нет: ни один лад от этой ноты не содержит все ноты аккорда. Ниже — ближайшие неполные варианты; они не являются полностью подходящими.", "No full matches: none of the modes built on this note contains all chord tones. The closest partial matches are shown below; they are not fully suitable.")
		_info_label.add_theme_color_override("font_color", UiTheme.TENSION)

	_rebuild_detail(flat)

func _rebuild_detail(flat: bool) -> void:
	UiTheme.clear_children(_detail_box)
	var tonic = int(state.root_pc)
	var mode_id = str(state.mode_id)
	var mode = MusicData.mode_by_id(mode_id)
	var fit = state.fit_for_mode(mode_id)
	var chord_symbol = Theory.chord_symbol(tonic, str(state.chord_id), flat)

	var head = HBoxContainer.new()
	head.add_theme_constant_override("separation", 8)
	_detail_box.add_child(head)
	var title = HelpLink.make_link_button("%s · %s" % [Theory.note_label(tonic, flat), Theory.mode_full_title(mode_id)], 19, UiTheme.TEXT, "mode_" + mode_id, state, Loc.t("Открыть статью о ладе", "Open the article about this mode"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(title)
	if not fit.is_empty():
		if bool(fit["full"]):
			head.add_child(UiTheme.make_chip(Loc.t("Подходит", "Fits"), UiTheme.STABLE_BG, UiTheme.STABLE_FG))
		else:
			head.add_child(UiTheme.make_chip(Loc.t("Неполное совпадение", "Partial match"), UiTheme.TENSION_BG, UiTheme.TENSION_FG))

	_detail_box.add_child(HelpLink.make_link_button(Loc.t("Формула ступеней: {formula}   (b — бемоль, # — диез)", "Scale formula: {formula}   (b — flat, # — sharp)", {"formula": str(mode["formula"])}), 15, UiTheme.TEXT, "scale_degrees", state, Loc.t("Справка: ступени лада", "Help: scale degrees")))

	var notes_flow = HFlowContainer.new()
	notes_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	notes_flow.add_theme_constant_override("h_separation", 8)
	notes_flow.add_theme_constant_override("v_separation", 8)
	_detail_box.add_child(notes_flow)
	var chord_pcs = Theory.chord_pcs(tonic, str(state.chord_id))
	for pc in Theory.scale_pcs(tonic, mode_id):
		var note = int(pc)
		var chip = null
		if note in chord_pcs:
			chip = UiTheme.make_chip("● " + Theory.note_label(note, flat), UiTheme.CHORD_BG, UiTheme.CHORD_FG)
			chip.tooltip_text = Loc.t("Нота входит в выбранный аккорд", "This note is in the selected chord")
		else:
			chip = UiTheme.make_chip("○ " + Theory.note_label(note, flat), UiTheme.SCALE_BG, UiTheme.SCALE_FG)
			chip.tooltip_text = Loc.t("Нота лада, которой нет в выбранном аккорде", "A mode note that is not in the selected chord")
		notes_flow.add_child(chip)
	_detail_box.add_child(UiTheme.make_label(Loc.t("● — ноты выбранного аккорда (жёлтые), ○ — остальные ноты лада (синие).", "● — selected chord tones (gold), ○ — other notes of the mode (blue)."), 13, UiTheme.MUTED))

	_detail_box.add_child(_make_body(Loc.t("Часто описывают как: {mood}. Это распространённые ассоциации, а не объективные или обязательные свойства лада. Подробнее: [[mode_{id}|о ладе]] · [[interval_ear|как слышать лады]].", "Often described as: {mood}. These are common associations, not objective or mandatory properties of the mode. More: [[mode_{id}|about the mode]] · [[interval_ear|how to hear modes]].", {"mood": Loc.field(mode, "mood"), "id": mode_id}), 15, UiTheme.TEXT))
	_detail_box.add_child(UiTheme.make_label(Loc.t("Отличие от ионийского: {diff}.", "Difference from Ionian: {diff}.", {"diff": Theory.mode_diff_details(tonic, mode_id, flat)}), 14, UiTheme.MUTED))
	if not fit.is_empty():
		_detail_box.add_child(_make_body(Loc.t("Почему предложен: ", "Why it is suggested: ") + Recommendations.fit_reason(fit, flat) + Loc.t(" Подробнее: [[chord_basics|аккорд]] · [[mode_scale_key|тоника и лад]].", " More: [[chord_basics|chord]] · [[mode_scale_key|tonic and mode]]."), 15, UiTheme.TEXT))

	var compare_panel = UiTheme.make_panel(UiTheme.PANEL_ALT, 12, 10, 8)
	_detail_box.add_child(compare_panel)
	var compare_box = VBoxContainer.new()
	compare_box.add_theme_constant_override("separation", 4)
	compare_panel.add_child(compare_box)
	if state.fits.size() > 0:
		compare_box.add_child(HelpLink.make_link_button(Loc.t("Чем отличаются подходящие лады", "How the fitting modes differ"), 16, UiTheme.TEXT, "modes_overview", state, Loc.t("Справка: обзор диатонических ладов", "Help: overview of diatonic modes")))
		for fit_item in state.fits:
			var fit_mode_id = str(fit_item["mode_id"])
			var fit_line = "%s — %s." % [Theory.mode_label(tonic, fit_mode_id, flat), Theory.mode_diff_details(tonic, fit_mode_id, flat)]
			compare_box.add_child(_make_body(HelpLink.markup_from_plain("• " + fit_line, MODE_TERMS), 14, UiTheme.TEXT))
	else:
		compare_box.add_child(UiTheme.make_label(Loc.t("Полных совпадений нет", "No full matches"), 16, UiTheme.TENSION, false))
		compare_box.add_child(_make_body(Loc.t("Ни один из семи ладов от этой ноты не содержит все ноты аккорда. В списке слева показаны ближайшие неполные варианты: используйте их для сравнения, а не как готовую рекомендацию. Подробнее: [[modes_overview|диатонические лады]] · [[chord_scale|аккорд и гамма]].", "None of the seven modes on this note contains all chord tones. The closest partial matches are shown in the list: use them for comparison, not as a ready recommendation. More: [[modes_overview|diatonic modes]] · [[chord_scale|chords and scales]]."), 14, UiTheme.TEXT))

	var other_panel = UiTheme.make_panel(UiTheme.PANEL_DARK, 12, 10, 8)
	_detail_box.add_child(other_panel)
	var other_box = VBoxContainer.new()
	other_box.add_theme_constant_override("separation", 4)
	other_panel.add_child(other_box)
	other_box.add_child(HelpLink.make_link_button(Loc.t("Другие тоники: тот же аккорд в других ладах", "Other tonics: the same chord in other modes"), 16, UiTheme.TEXT, "mode_scale_key", state, Loc.t("Справка: тоника и гармонический центр", "Help: tonic and tonal center")))
	if state.shifted.size() > 0:
		other_box.add_child(_make_body(Loc.t("Одни и те же ноты звучат по-разному в зависимости от [[mode_scale_key|тоники]] и гармонического центра. Ниже — примеры, а не совет сменить центр.", "The same notes sound different depending on the [[mode_scale_key|tonic]] and tonal center. The examples below are illustrations, not advice to change the center."), 13, UiTheme.MUTED))
		var count = mini(6, state.shifted.size())
		for i in range(count):
			var other_fit = state.shifted[i]
			var other_tonic = int(other_fit["tonic_pc"])
			var other_line = Loc.t(
				"• {mode}: аккорд {chord} здесь — {degree} ступень. Тоника лада — {tonic}, поэтому «домом» звучит {tonic_short}, а не {root_short}.",
				"• {mode}: chord {chord} is degree {degree} here. The mode tonic is {tonic}, so {tonic_short} sounds like home, not {root_short}.",
				{
					"mode": Theory.mode_label(other_tonic, str(other_fit["mode_id"]), flat),
					"chord": chord_symbol,
					"degree": Theory.degree_roman(int(other_fit["degree"])),
					"tonic": Theory.note_label(other_tonic, flat),
					"tonic_short": Theory.short_name(other_tonic, flat),
					"root_short": Theory.short_name(tonic, flat)
				}
			)
			other_box.add_child(_make_body(HelpLink.markup_from_plain(other_line, MODE_TERMS), 14, UiTheme.TEXT))
		if state.shifted.size() > count:
			other_box.add_child(UiTheme.make_label(Loc.t("Показаны первые {shown} из {total} примеров.", "Showing the first {shown} of {total} examples.", {"shown": count, "total": state.shifted.size()}), 13, UiTheme.MUTED))
	else:
		other_box.add_child(UiTheme.make_label(Loc.t("Полных совпадений с другими тониками среди диатонических ладов тоже нет.", "There are no full matches with other tonics among the diatonic modes either."), 14, UiTheme.MUTED))

func _on_mode_selected(index: int) -> void:
	state.set_mode(str(_mode_list.get_item_metadata(index)))
